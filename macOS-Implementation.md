# 🍎 PostureFlow for macOS: Architecture & Implementation

> **Dynamic security posture, Apple Silicon hardware power management, and lifestyle workflow orchestrator for macOS.**

`PostureFlow for macOS` brings the contextual security, hardware power scaling, and automated posture switching of PostureFlow to macOS (Ventura 13, Sonoma 14, Sequoia 15, and macOS 27) and Apple Silicon MacBooks (M1/M2/M3/M4). 

Built natively in modern **Swift 5.9+ / Swift 6** with **SwiftUI**, it integrates into the macOS Menu Bar via `MenuBarExtra`, providing visual status through a dynamic posture-aware security shield, 1-click posture cycling, autonomous Wi-Fi shifting via `CoreWLAN`, zero-overhead app triggers via `NSWorkspace` notifications, and hardened perimeter defense via macOS's native `pfctl` (Packet Filter).

---

## 🏛️ System Architecture

```mermaid
graph TB
    subgraph "User Space (Unprivileged)"
        UI["MenuBarExtra (SwiftUI)<br/>Dynamic Security Shield Indicator"]
        GUI["Security Cockpit Window<br/>Multi-Tab Preferences"]
        CLI["postureflow CLI<br/>Terminal Command Tool"]
        
        Orchestrator["PostureStateStore (MainActor)<br/>State Management & Logic"]
        AutoFlow["AutoFlow Engine<br/>CoreWLAN + NWPathMonitor"]
        Triggers["Trigger Engine<br/>NSWorkspace Event-Driven"]
        Schedule["Circadian Engine<br/>Timer / Local Time"]
        
        UI --> Orchestrator
        GUI --> Orchestrator
        CLI --> Orchestrator
        
        AutoFlow --> Orchestrator
        Triggers --> Orchestrator
        Schedule --> Orchestrator
    end

    subgraph "Privilege Boundary (XPC Channel)"
        XPCClient["XPC Client (NSXPCConnection)<br/>Audit Token Validation"]
        XPCServer["XPC Service Listener<br/>com.postureflow.helper"]
        XPCClient <==> |Mach Message / XPC| XPCServer
        Orchestrator --> XPCClient
    end

    subgraph "Root / System Space (Privileged Helper)"
        Daemon["postureflowd (SMAppService)<br/>Privileged Helper Tool"]
        PFEngine["Packet Filter (pfctl)<br/>Anchored Firewall Rules"]
        PowerEngine["Power & Sleep<br/>pmset / IOPowerSources"]
        
        XPCServer --> Daemon
        Daemon --> PFEngine
        Daemon --> PowerEngine
    end
```

---

## ⚖️ Linux vs. macOS Architectural Mapping

| Capability | Linux (`PostureFlow`) | macOS (`PostureFlow for Mac`) | Technical Implementation in Swift |
| :--- | :--- | :--- | :--- |
| **Top Status Indicator** | `org.kde.StatusNotifierItem` + `D-Bus` | **SwiftUI `MenuBarExtra`** | Native security shield glyphs (`checkmark.shield.fill`, `shield.lefthalf.filled`, `shield.checkerboard`, `lock.shield.fill`) |
| **Firewall Engine** | `ufw` / `iptables` | **`pfctl` (Packet Filter)** | Dedicated anchor rules (`/etc/pf.anchors/com.postureflow`) |
| **Corporate VPN Trust** | Whitelist `tun+`, `wg+`, `tailscale+` | Whitelist **`utun*`** interfaces | Stateful pass rules on all active `utun` virtual devices |
| **Network Sensing (Auto-Flow)**| `NetworkManager` D-Bus polling | **`CoreWLAN` + `NWPathMonitor`** | Pure event-driven callbacks (0% CPU polling) |
| **App-Aware Triggers** | `/proc` comm scanner | **`NSWorkspace.notificationCenter`** | Instant notifications on app launch/termination (0% CPU polling) |
| **CPU / Hardware Power** | Intel P-state EPP / `system76-power` | **Apple Silicon QoS + `pmset`** | Low Power Mode (`pmset -a lowpowermode`), `displaysleep` |
| **Battery Telemetry** | Linux Sysfs `/sys/class/power_supply/` | **`IOPSGetPowerSourceDescription`** | Native `IOPowerSources` C-API bridge |
| **Privilege Model** | D-Bus System Daemon + Polkit | **Privileged Helper via Mach XPC** | macOS 13+ `SMAppService.daemon` with Mach port XPC |
| **Anti-Evil Twin Defense** | Gateway ARP fingerprinting | **CoreWLAN BSSID + ARP MAC** | Compares BSSID & default gateway ARP against trusted network profiles |
| **Credential Cloaking** | Memory purge & chmod | **SSH agent purge + chmod 000** | Purges `ssh-agent -D`, revokes `~/.aws/credentials`, locks 1Password/Bitwarden |
| **Encrypted DNS & Anti-Leak** | `systemd-resolved` drop-ins | **`scutil` + `pfctl` port 53 drop** | Quad9 / Cloudflare DoT/DNSSEC; drops plain-text port 53 in Travel mode |
| **Global Shortcuts & Siri** | Desktop environment keybindings | **App Intents & NSEvent Global Hotkeys** | `⌃⌥⌘1-4`, `⌃⌥⌘K`, Apple Shortcuts App & Siri voice commands |

---

## 🔒 Privilege Separation & Security Model

macOS enforces strict sandboxing and security boundaries. To modify system networking (`pfctl`) or display sleep without requiring the user to run the entire GUI as `root`, PostureFlow adopts Apple’s **Privileged Helper Tool** pattern:

### 1. Unprivileged Front-End (`PostureFlowApp`)
* Runs in user space as the logged-in desktop user.
* Operates in accessory mode (`NSApp.setActivationPolicy(.accessory)`), living in the menu bar without cluttering the Dock.
* Stores user preferences in `~/.config/postureflow/config.json`.
* Communicates with the background helper via typed Mach XPC.

### 2. Privileged Helper Tool (`com.postureflow.helper`)
* Registered via **`SMAppService.daemon(plistName: "com.postureflow.helper.plist")`** (macOS 13 Ventura+).
* Runs as `root` in system space.
* Validates caller code signing and entitlements via audit tokens.
* Only accepts structured operations:
  ```swift
  @objc(PostureFlowHelperProtocol)
  public protocol PostureFlowHelperProtocol {
      func getVersion(with reply: @escaping (String) -> Void)
      func querySystemState(with reply: @escaping (String, Bool, Bool, Bool, String?) -> Void)
      func applyPosture(mode: String, with reply: @escaping (Bool, String?) -> Void)
      func applyFirewallRules(rules: [String], anchor: String, with reply: @escaping (Bool, String?) -> Void)
      func setLowPowerMode(enabled: Bool, with reply: @escaping (Bool, String?) -> Void)
      func setDisplaySleep(minutes: Int, with reply: @escaping (Bool, String?) -> Void)
      func setBluetoothEnabled(_ enabled: Bool, with reply: @escaping (Bool, String?) -> Void)
      func restoreFirewallDefaults(with reply: @escaping (Bool, String?) -> Void)
  }
  ```

---

## 🛡️ Subsystem Deep Dive

### 1. Packet Filter (`pfctl`) Anchoring Engine
macOS uses the OpenBSD-derived Packet Filter (`pf`). To maintain system stability and avoid conflicting with macOS native services, PostureFlow isolates all rules in a dedicated **anchor**:

* **Anchor Path:** `/etc/pf.anchors/com.postureflow`
* **Anchor Reference in `/etc/pf.conf`:**
  ```pf
  anchor "com.postureflow"
  load anchor "com.postureflow" from "/etc/pf.anchors/com.postureflow"
  ```
* **Per-Posture Packet Filter Rules:**
  * 🏠 **Home:** Allows Bonjour/AirDrop (`5353/udp`), LAN private subnets (`192.168.0.0/16`, `10.0.0.0/8`, `172.16.0.0/12`), and Steam gaming (`27031-27040`); blocks unsolicited external WAN traffic.
  * 💼 **Work:** Blocks LAN development ports from the local network; permits CUPS printing (`631`); passes all VPN traffic on `utun*` interfaces.
  * 💻 **Dev:** Opens local development ports (`3000`, `5173`, `8000`, `8080`) on loopback and LAN.
  * ✈️ **Travel:** Strict hostile perimeter lockdown. Drops all unsolicited ICMP echo requests (stealth mode) and blocks all inbound traffic.

### 2. Autonomous Context (Auto-Flow for Mac)
Polling is completely eliminated by combining `CoreWLAN` and `Network.framework`:
* **`NWPathMonitor`:** Detects network interface state transitions and VPN tunnel establishment (`utun*`).
* **`CWWiFiClient`:** Resolves the currently connected Wi-Fi SSID.
* Switches postures dynamically upon network shifts (e.g. connecting to office Wi-Fi automatically switches to **Work** posture).

### 3. App-Aware Dynamic Triggers
Listens directly to `NSWorkspace.notificationCenter` for process lifecycle events:
* **Video Collaboration Suite:** Detecting `us.zoom.xos`, `com.microsoft.teams2`, or `com.tinyspeck.slackmacgap` switches to **Work** posture, ensuring maximum performance without CPU throttling.
* **Developer Suite:** Detecting `com.apple.dt.Xcode`, `com.microsoft.VSCode`, or `com.jetbrains.intellij` switches to **Dev** posture.
* Reverts seamlessly to baseline when monitored applications terminate.

### 4. Apple Silicon Power & Battery Telemetry
* **Low Power Mode:** Controlled programmatically via `pmset -a lowpowermode 1/0`. Active during Travel posture to cap SoC frequencies and lower screen refresh rates for battery preservation.
* **Display Sleep:** Configured via `pmset -a displaysleep <minutes>` (15m Home, 10m Work, 30m Dev, 3m Travel).
* **Battery Telemetry:** Queries native battery health and AC charging status via `IOPSCopyPowerSourcesInfo()`.

---

## 🎨 UI & Presentation Layer

### 1. MenuBarExtra Top Status Item
The primary interface is a lightweight SwiftUI `MenuBarExtra`:
* Displays profile SF Symbol with dynamic status rendering.
* Top card features live 100-point security score (e.g., `95/100 (Grade A+)`), connected SSID, and VPN shield indicator.
* 1-click posture selector with active checkmarks.
* Quick toggles for Auto-Flow, App Triggers, and Circadian Schedule.

### 2. SF Symbol Design Matrix

| Posture | SF Symbol | Accent Color | Behavior |
| :--- | :--- | :--- | :--- |
| 🏠 **Home** | `house.fill` | `#10B981` (Emerald) | LAN trusted, AirDrop/Bonjour open |
| 💼 **Work** | `briefcase.fill` | `#3B82F6` (Sapphire) | VPN trusted, dev ports blocked to LAN |
| 💻 **Dev** | `chevron.left.forwardslash.chevron.right` | `#F59E0B` (Amber) | Local dev servers exposed (3000, 5173, etc.) |
| ✈️ **Travel** | `airplane` | `#EF4444` (Crimson) | Strict packet filter lockdown, Low Power Mode |

### 3. Security Cockpit Window
A multi-tab preferences window accessible via `Cmd+,`:
* **General:** Posture score breakdown and recommendations.
* **Auto-Flow:** SSID-to-posture network associations.
* **App Triggers:** Bundle ID mapping editor.
* **Security & Power:** Packet filter status, Low Power Mode state, and privileged helper registration.

---

## 📁 Repository & Codebase Structure

Located in the `macos/` directory of the PostureFlow repository:

```text
macos/
├── Package.swift                             # SwiftPM manifest (macOS 13+ / Swift 5.9+)
├── README.md                                 # macOS documentation & developer guide
├── Resources/
│   ├── com.postureflow.helper.plist          # Launchd daemon service definition
│   └── PostureFlow.entitlements              # Security & network entitlements
├── Sources/
│   ├── PostureFlowShared/                    # Shared library across app, daemon, and CLI
│   │   ├── Models/
│   │   │   ├── PostureMode.swift             # Home, Work, Dev, Travel posture definitions
│   │   │   ├── PostureScore.swift            # 100-point security scoring engine
│   │   │   └── PostureConfig.swift           # Configuration schema (~/.config/postureflow/)
│   │   └── IPC/
│   │       └── PostureFlowHelperProtocol.swift # Mach XPC protocol definition
│   ├── PostureFlowApp/                       # MenuBarExtra SwiftUI application
│   │   ├── App/
│   │   │   ├── PostureFlowApp.swift          # Main entrypoint with MenuBarExtra scene
│   │   │   ├── AppDelegate.swift             # Accessory mode & window manager
│   │   │   └── StateStore.swift              # MainActor reactive state container
│   │   ├── Views/
│   │   │   ├── StatusCardView.swift          # Top popover card with live score
│   │   │   ├── MenuContentView.swift         # Profile switcher & automation toggles
│   │   │   └── SettingsView.swift            # Multi-tab Security Cockpit window
│   │   ├── Engines/
│   │   │   ├── AutoFlowMonitor.swift         # CoreWLAN + NWPathMonitor event monitor
│   │   │   ├── AppTriggerEngine.swift        # NSWorkspace.notificationCenter event engine
│   │   │   └── CircadianScheduler.swift      # Local time and schedule manager
│   │   └── IPC/
│   │       └── XPCClient.swift               # Typed async/await XPC client
│   ├── PostureFlowHelper/                    # Privileged Root Helper Daemon
│   │   ├── main.swift                        # Mach service listener entrypoint
│   │   ├── HelperService.swift               # Implementation of PostureFlowHelperProtocol
│   │   ├── PacketFilterManager.swift         # pfctl anchor generator & controller
│   │   └── PowerManager.swift                # pmset Low Power Mode & battery telemetry
│   └── postureflow-cli/                      # Terminal CLI tool for macOS
│       └── main.swift                        # Command-line flags and argument parser
└── Tests/
    ├── PostureFlowSharedTests/
    │   └── PostureModelTests.swift           # Tests for posture metadata & scoring
    └── PostureFlowHelperTests/
        └── PacketFilterManagerTests.swift    # Tests for pfctl anchor generation
```

---

## 🛠️ Build & Development Runbook

### Prerequisites
* macOS 13.0 (Ventura) or later
* Xcode 15.0+ or Swift 5.9+ toolchain

### Building with Swift Package Manager
```bash
cd macos

# Build all targets
swift build

# Run unit tests
swift test
```

### Running the CLI
```bash
swift run postureflow --status
swift run postureflow --score
swift run postureflow --work
swift run postureflow --travel
```

### Running the MenuBarExtra App
```bash
swift run PostureFlowApp
```

### Registering the Privileged Helper Daemon
On macOS Ventura and later, helper tools are registered via `SMAppService`:
```swift
let service = SMAppService.daemon(plistName: "com.postureflow.helper.plist")
try service.register()
```
Or manually via launchd for development:
```bash
sudo cp Resources/com.postureflow.helper.plist /Library/LaunchDaemons/
sudo cp .build/debug/PostureFlowHelper /Library/PrivilegedHelperTools/com.postureflow.helper
sudo launchctl load -w /Library/LaunchDaemons/com.postureflow.helper.plist
```

---

## 🤖 Continuous Integration

Every push to `main` or pull request affecting `macos/**` triggers the automated GitHub Actions workflow [.github/workflows/macos.yml](https://github.com/mzia/PostureFlow/blob/main/.github/workflows/macos.yml) executing `swift build` and `swift test` on Apple Silicon / macOS 14 runners.

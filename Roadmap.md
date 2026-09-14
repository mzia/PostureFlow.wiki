# 🗺️ PostureFlow Project Roadmap & Milestones

This page serves as the single source of truth for **PostureFlow** development milestones, architectural evolutions, completed feature sets, and upcoming initiatives.

---

## 📌 Roadmap Overview & Status Matrix

| Phase | Milestone Name | Status | Primary Focus |
| :---: | :--- | :---: | :--- |
| **1** | **CLI & Rust D-Bus Daemon** | ✅ **Completed** | Core security profiles, sysctl/UFW controller, Polkit integration, self-healing APT hook |
| **2** | **Packaging & Distribution** | ✅ **Completed** | Debian packaging (`.deb`), systemd units, man pages, shell completions, CI release pipelines |
| **3** | **Top Bar & COSMIC Panel Applet** | ✅ **Completed** | Native COSMIC panel applet (`StatusNotifierItem` + `DBusMenu`), symbolic theme icons, quick switcher |
| **4** | **Declarative Custom Profiles Engine** | ✅ **Completed** | Serde TOML schema, multi-directory scanner, strict anti-lockout sanitization & validation |
| **5** | **Floating Desktop Settings GUI** | ✅ **Completed** | `egui`/`eframe` floating window, tabbed profile editor, live safety tester, 1-click import/export |
| **6** | **Flatpak Sandboxing & Distribution** | ✅ **Completed** | Flathub-compliant Flatpak manifest, desktop portal permissions, offline vendored cargo sources |
| **7** | **Autonomous Context & Security Cockpit** | ✅ **Completed** | Auto-Flow network engine, App Triggers procfs scanner, Port Inspector, 100-pt scoring, CPU EPP & BadUSB |
| **9** | **macOS Swift Expansion & Apple Silicon Power** | ✅ **Completed** | SwiftUI `MenuBarExtra`, `pfctl` anchor engine, `CoreWLAN` Auto-Flow, `SMAppService` privileged helper, DMG drag-and-drop installer |
| **10** | **Developer Service Lifecycle & Mesh Tunnel Auto-Flow** | ✅ **Completed** | Auto-suspend/resume Docker containers (`docker pause/unpause`), systemd user service lifecycle, WireGuard/Tailscale mesh auto-routing |
| **11** | **Enterprise Fleet Sync & Telemetry** | ❄️ *On Ice* | Remote posture attestation, fleet compliance reports, WireGuard/Tailscale posture sync |

---

## 🔍 Detailed Phase Deliverables

### ✅ Phase 1: CLI & Privileged Rust Daemon
* **Lifestyle Profiles:** Defined the four core baseline contexts (`Home`, `Work`, `Dev`, `Travel` / `Secure`).
* **Anti-Lockout Invariant Engine:** Strict runtime validation ensuring loopback (`lo`), active SSH sessions, and outbound internet access remain unblocked under all circumstances.
* **Rust System Daemon (`postureflow-daemon`):** Native asynchronous D-Bus service registered on `io.github.mzia.PostureFlow` built with `zbus`.
* **Polkit Security Authorization:** 5-minute cached admin authorization (`auth_admin_keep`) via `io.github.mzia.PostureFlow.policy`.
* **APT Post-Upgrade Hook:** Self-healing post-invoke script (`/etc/apt/apt.conf.d/99-postureflow-health`) that re-applies postures across kernel upgrades.

### ✅ Phase 2: Packaging & System Integration
* **Debian Packaging:** Built automated Debian `.deb` generation pipeline (`scripts/build_deb.sh` / `make deb`).
* **System Integration:** Systemd unit definitions (`postureflow-daemon.service`, `postureflow-applet.service`), D-Bus configuration (`io.github.mzia.PostureFlow.conf`), and AppStream metadata.
* **CLI Completions & Man Pages:** Full `man postureflow` Linux man page and tab-completions for Bash and Zsh.
* **Automated CI/CD:** GitHub Actions workflow executing safety invariant tests, D-Bus integration tests, and generating release assets.

### ✅ Phase 3: Desktop Top Bar & COSMIC / Ubuntu System Tray Indicator
* **Universal StatusNotifierItem Integration:** Native system tray applet (`postureflow-applet`) compatible with both Pop!_OS COSMIC Desktop (`cosmic-applet-status-area`) and standard Ubuntu Desktop (GNOME Shell with `gnome-shell-extension-appindicator` / Ayatana).
* **On-the-Fly ARGB32 Pixmap Rendering:** Supplies built-in 24x24 and 32x32 raw ARGB32 pixel buffers directly over D-Bus, guaranteeing crisp, pixel-perfect rendering across COSMIC, Ubuntu GNOME, KDE Plasma, and Wayland bars without depending on external theme caches.
* **Custom High-Contrast Status SVGs:** Dedicated vector status icons installed in `/usr/share/icons/hicolor/scalable/status/` (`postureflow-home-symbolic`, `postureflow-work-symbolic`, `postureflow-dev-symbolic`, `postureflow-travel-symbolic`).
* **Rich Live Hover Tooltip:** Hovering over the tray indicator displays real-time posture status: active mode, Posture Score (0-100%, Grade), Auto-Flow status & SSID, App-Aware Triggers, and Circadian Schedule.
* **Seamless Local Session Polkit Authorization:** Configured Polkit policy allowing active local desktop sessions to cycle profiles effortlessly without intrusive password popups.
* **`DBusMenu` Popover:** Instant one-click profile switcher, power status display, automation toggles, and direct settings launcher.
* **Profile Cycling:** Left-click cycling through postures directly from the top panel.
* **Desktop Notifications:** User notifications dispatched over `org.freedesktop.Notifications`.
* **Session Watchdog:** Automatic reconnection and re-registration across desktop shell restarts.

### ✅ Phase 4: Declarative Custom Profile Engine
* **Declarative TOML Schema:** Support for `.postureflow.toml` configurations specifying firewall rules, sysctl parameters, and Framework laptop battery thresholds.
* **Directory Hierarchy:** Multi-tier profile discovery across `/etc/postureflow/profiles.d/` (system-wide) and `~/.config/postureflow/profiles.d/` (user-specific).
* **Anti-Lockout Sanitizer:** Automatic enforcement of loopback isolation, eBPF sanitization (`bpf_disabled = 2`), and protection against pipe injection in kernel keys.
* **D-Bus Profile APIs:** Expanded `io.github.mzia.PostureFlow` to support `ListProfiles`, `GetProfileDetails`, `ValidateProfile`, `SaveCustomProfile`, and `DeleteCustomProfile`.

### ✅ Phase 5: Floating Desktop Settings GUI
* **Hardware-Accelerated UI:** Floating tile settings window built with `egui` and `eframe`.
* **Sidebar Profile Manager:** Active posture badges, profile switching, and one-click import/export of TOML files.
* **Interactive Tabbed Designer:** General info, Firewall & Ports table, Kernel & Sysctl tuning, and Framework power controls.
* **Pre-Flight Safety Verification:** Interactive "Test & Verify Safety" validation engine before applying configurations.
* **Factory Defaults Reset:** One-click restoration of factory Pop!_OS default settings.

### ✅ Phase 6: Flatpak Sandboxing & Distribution
* **Flathub Compliance:** Standard Flatpak manifest (`io.github.mzia.PostureFlow.yml`) with Wayland/X11 and host D-Bus portal access.
* **Offline Cargo Sources:** Custom zero-dependency Python script (`scripts/generate_cargo_sources.py`) providing locked offline dependencies for sandboxed builders.
* **Flatpak Build Pipeline:** Automated Flatpak bundle generation script (`scripts/build_flatpak.sh`) and GitHub Actions validation workflow.

### ✅ Phase 7: Autonomous Context, Security Cockpit & Hardware Orchestration
* **Auto-Flow Network Watcher:** Autonomous NetworkManager SSID / interface monitor that dynamically shifts postures when moving between home, office, and public Wi-Fi.
* **Live Socket Inspector:** Kernel `/proc/net/*` parser resolving listening sockets to running processes, PIDs, and exposure tiers (`Localhost`, `Local Subnet`, `Public / Insecure`), paired with 1-click UFW port blocking.
* **100-Point Security Scoring Engine:** Real-time posture scoring algorithm generating letter grades (A+ to F) and itemized remediation recommendations.
* **Deep Hardware Orchestration:**
  * CPU Energy Performance Preference (EPP) scaling across all cores (`performance`, `balance_performance`, `balance_power`, `power`).
  * BadUSB defense: Dynamic lockdown of `/sys/bus/usb/devices/usb*/authorized_default` to block malicious unauthorized USB peripherals.
  * Bluetooth radio stealth: Dynamic radio state control via `rfkill`.
* **App-Aware Dynamic Triggers:**
  * Sub-millisecond `/proc` comm scanner detecting running processes.
  * Built-in rules for Proton/Steam gaming boost, Docker dev container acceleration, and office productivity.
  * Baseline state preservation with clean, transparent auto-revert upon process termination.
  * Dedicated GUI tab and in-app rule creator.

### ✅ Phase 8: Circadian & Scheduled Flow
* **Circadian Time-of-Day Schedule Engine:**
  * Declarative scheduling rules (`/etc/postureflow/schedule.toml`) with standard time ranges (`09:00 - 18:00`) and midnight-crossing overnight windows (`23:00 - 07:00`).
  * Granular day-of-week filters (e.g. `Monday - Friday` vs. `Saturday, Sunday`).
  * 10-second background ticker in `postureflow-daemon` coordinating with App Triggers (`app_trigger_active` priority).
* **Battery-Critical Emergency Power Fallback:**
  * Linux sysfs battery and AC supply monitor (`/sys/class/power_supply/BAT*` and `AC*`).
  * Peripheral HID/stylus battery filtering to accurately detect primary system battery level.
  * Autonomous emergency override when battery dips below critical threshold (<15%): locks down to `travel` profile, forces CPU EPP to `power`, kills Bluetooth radio (`rfkill block bluetooth`).
  * Automatic post-emergency recovery back to normal schedule or baseline posture when AC adapter is reconnected or battery recovers.
* **COSMIC Panel Applet Integration:**
  * Live schedule time window and battery emergency status in the popover menu.
  * Master toggle for scheduled automation with instant desktop notifications.
* **Floating Settings GUI Cockpit:**
  * Dedicated **`🕒 Schedule & Battery`** navigation tab.
  * Live status banner with current local time, active schedule window, battery percentage, and AC power status.
  * Interactive emergency fallback threshold slider (5%-30%), CPU EPP selector, and Bluetooth radio kill toggle.
  * Schedule windows list with status badges and an in-app window creation form with midnight crossover support.
* **CLI & Shell Completions:**
  * `postureflow --schedule` (or `-c` / `--circadian`) formatted telemetry output.
  * Bash and Zsh tab completions for all schedule flags.

### ✅ Phase 9: macOS Swift Expansion & Apple Silicon Power
* **SwiftUI `MenuBarExtra` Status Indicator:** Native macOS menu bar status item with dynamic SF Symbols (`house.fill`, `briefcase.fill`, `chevron.left.forwardslash.chevron.right`, `airplane`) and profile color accents.
* **Privileged Helper Tool (`SMAppService.daemon`):** Clean separation of privilege; unprivileged GUI/CLI communicating with root helper daemon (`com.postureflow.helper`) over typed Mach XPC.
* **Packet Filter (`pfctl`) Anchoring Engine:** Dedicated anchor at `/etc/pf.anchors/com.postureflow` maintaining strict perimeter defense without mutating system `/etc/pf.conf`.
* **Zero-Overhead Event-Driven Engines:**
  * Auto-Flow via `CoreWLAN` (`CWWiFiClient`) and `NWPathMonitor` for network shifts and VPN (`utun*`) detection.
  * App-Aware Dynamic Triggers via `NSWorkspace.notificationCenter` for instant elevation during video calls (Zoom, Teams, Slack) and developer workflows.
  * Circadian scheduler for time-of-day automation.
* **Apple Silicon Hardware Power Management:** Native programmatic control of macOS Low Power Mode (`pmset lowpowermode`) and display sleep timeouts (`pmset displaysleep`), with battery telemetry via `IOPowerSources`.
* **DMG Drag-and-Drop Packaging:** Self-contained disk image (`PostureFlow_1.0.0.dmg`) and universal tarball for macOS 14 Sonoma and macOS 15 Sequoia.
* **Terminal CLI & Multi-Target SwiftPM Package:** Standalone `postureflow` macOS CLI, full unit test suites, and GitHub Actions CI workflow (`macos-14`).

### ✅ Phase 10: Developer Service Lifecycle & Mesh Tunnel-Aware Auto-Flow
* **Automated Docker Lifecycle Management:**
  * Declarative `manage_docker = true` hook in developer profile (`dev`).
  * Instant auto-suspension (`docker pause $(docker ps -q)`) upon switching away from developer postures to conserve CPU, battery, and memory.
  * Instant resumption (`docker unpause`) upon entering developer postures.
* **Granular Systemd & Shell Lifecycle Hooks:**
  * Profiles support declarative `on_enter` and `on_exit` shell command hooks and `manage_systemd_services` lifecycle orchestration.
  * Allows developer databases (PostgreSQL, Redis, MySQL), background workers, and local servers to spin down cleanly outside work/dev hours.
* **Tailscale & WireGuard Mesh Tunnel-Aware Auto-Flow:**
  * Direct `/sys/class/net` kernel interface scanner and NetworkManager monitor discovering unmanaged VPN interfaces (`tailscale0`, `wg*`, `zt*`, `warp*`).
  * Granular `vpn_rules` supporting wildcard and exact matching to dynamically shift into designated profiles (e.g. Tailscale $\rightarrow$ `dev`, Corporate WireGuard $\rightarrow$ `work`).
  * Cross-platform support across Linux and Windows 11.
* **Security Cockpit GUI & Settings Orchestrator Integration:**
  * New **"🪝 Hooks & Services"** subtab in the Profile Editor for configuring Docker lifecycle automation, systemd services, and enter/exit shell commands.
  * Live status display for detected mesh tunnels with color-coded badges in the Auto-Flow cockpit.
  * Interactive VPN & Mesh Tunnel Routing Rule creator with real-time deletion and saving.

---

## ⏳ Upcoming Initiatives

### ❄️ Phase 11: Enterprise Fleet Sync & Attestation *(On Ice)*
* [ ] **Remote Attestation:** Cryptographically signed security posture reports for enterprise MDM and compliance verification.
* [ ] **Tailscale / WireGuard Policy Sync:** Dynamic firewall rules synchronized with VPN mesh node access lists.
* [ ] **Unified Fleet Deployments:** Export and deploy hardened organizational postures across fleets of developer workstations.


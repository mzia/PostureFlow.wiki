# 🍏 PostureFlow Installation Guide: macOS

> **Official Installation & Uninstallation Guide for macOS 27, macOS 15 ("Sequoia"), and macOS 14 ("Sonoma").**

---

## 📋 System Requirements & Target OS
* **Target Operating Systems:**
  * **macOS 27** (Apple Silicon arm64 & Intel x86_64)
  * **macOS 15** (Sequoia - Apple Silicon arm64 & Intel x86_64)
  * **macOS 14** (Sonoma - Apple Silicon arm64 & Intel x86_64)
  * **macOS 13** (Ventura - Apple Silicon arm64 & Intel x86_64)
* **Architecture:** Universal (Apple Silicon `arm64` & Intel `x86_64`)
* **Privileges:** Root/Administrator privileges (`sudo`) required for privileged helper daemon and packet filter (`pfctl`) anchor management.
* **Toolchain (for source build):** Xcode 15.4+ or Xcode Command Line Tools (`xcode-select --install`), Swift 5.9+ / Swift 6.

---

## 🛡️ Security Shield Icon & Native Menu Bar Display

PostureFlow for macOS features a dedicated Apple HIG security shield aesthetic:
* **App Icon (`AppIcon.icns` / `AppIcon.png`):** High-resolution obsidian squircle tile with metallic bevels, glowing gradient contour lines, and an illuminated cyber key shield emblem.
* **Dynamic Menu Bar Shield:** Real-time posture-aware security shield glyph in the macOS menu bar:
  * 🏠 **Home:** `checkmark.shield.fill` (Verified safe LAN perimeter)
  * 💼 **Work:** `shield.lefthalf.filled` (Corporate hardened perimeter)
  * 💻 **Dev:** `shield.checkerboard` (Agile developer testing matrix)
  * ✈️ **Travel:** `lock.shield.fill` (Maximum stealth lockdown)

---

## 📦 Package & Installation Options

* **Automated Installer Script:** `./install.sh` (Auto-detects macOS and delegates to `macos/install.sh`)
* **Automated Uninstaller Script:** `./uninstall.sh` (Auto-detects macOS and delegates to `macos/uninstall.sh`)
* **Disk Image Installer:** `dist/PostureFlow_1.0.0.dmg` (Standard macOS Drag-and-Drop Disk Image)
* **Distribution Archive:** `dist/postureflow_1.0.0_macos_universal.tar.gz` (Pre-built binary package)

---

## 🚀 Installation Instructions

### Option A: Automated Terminal Installation (Recommended)

Clone the repository and run the automated installer:

```bash
git clone https://github.com/mzia/PostureFlow.git
cd PostureFlow

# User-level installation (CLI in ~/.local/bin, App in ~/Applications):
./install.sh

# Full system installation (installs root pfctl firewall helper daemon & /usr/local/bin):
sudo ./install.sh
```

The installer automatically builds the Swift release binaries using the active Xcode toolchain, packages the security shield icon assets, configures the launchd helper daemon, and initializes `~/.config/postureflow/config.json`.

---

### Option B: Drag-and-Drop DMG Installation

1. **Mount Disk Image:**
   Double-click `PostureFlow_1.0.0.dmg` (under `dist/` or from Releases).
   
2. **Install to Applications:**
   Drag **PostureFlow.app** into the **Applications** folder shortcut.

3. **Launch the Application:**
   Open **PostureFlow** from Spotlight (`Cmd + Space` -> type `PostureFlow`) or from your `/Applications` folder:
   ```bash
   open /Applications/PostureFlow.app
   ```

4. **Grant Privileges & Register Background Helper:**
   * Click the PostureFlow shield icon in the top macOS Menu Bar.
   * Click the **Settings** icon (gear) -> Navigate to the **Security & Power** tab.
   * Under *Privileged Helper Tool*, click **Register Helper Tool**.
   * macOS will prompt with Touch ID or administrator credentials.
   * Once registered, the helper daemon (`com.postureflow.helper`) runs permanently via Apple's native `SMAppService`, applying `pfctl` firewall anchor rules without repeated password prompts.

---

## ✅ Verifying Installation

1. **Verify Background Service:**
   ```bash
   sudo launchctl list | grep com.postureflow.helper
   ```

2. **Verify CLI Status:**
   ```bash
   postureflow --status
   ```
   Displays the active posture, firewall policy, Low Power Mode state, and display sleep timeouts.

3. **Verify Security Score:**
   ```bash
   postureflow --score
   ```
   Displays the 100-point security audit score and grade (A+ to F).

4. **Verify Packet Filter Anchor:**
   ```bash
   sudo pfctl -s Rules -a "com.postureflow/*"
   ```

5. **Launch Menu Bar App:**
   ```bash
   open ~/Applications/PostureFlow.app
   ```
   The security shield icon will appear in your macOS menu bar showing real-time posture defense.

---

## ⚙️ macOS Usage Quick Reference

```bash
# Switch postures dynamically
postureflow --home       # Relaxed LAN, mDNS/AirDrop permitted
postureflow --work       # Corporate lockdown, VPN trusted, dev ports blocked to LAN
postureflow --dev        # Developer agility, local ports 3000, 5173, 8080 open
postureflow --travel     # Stealth lockdown, 100% inbound blocked, Low Power Mode

# Telemetry & Audits
postureflow --status     # Show live status
postureflow --score      # 100-point security score breakdown
postureflow --sensors-status # Camera/Microphone hardware privacy state
postureflow --tether-status  # YubiKey physical token tethering state
postureflow --honeypot-status # Armed decoy trap ports & intrusion incidents

# Model Context Protocol (MCP) Server for AI Assistants
postureflow mcp          # Start zero-trust stdio MCP server
```

---

## 🗑️ Uninstallation Instructions

```bash
cd PostureFlow
sudo ./uninstall.sh
```

### What Uninstallation Cleans:
1. Stops and unregisters the `launchd` daemon via `launchctl bootout`.
2. Removes `/Library/LaunchDaemons/com.postureflow.helper.plist`.
3. Removes `/Library/PrivilegedHelperTools/com.postureflow.helper`.
4. Flushes all PostureFlow packet filter rules via `pfctl -a "com.postureflow/*" -F all`.
5. Removes `/usr/local/bin/postureflow` and `/Applications/PostureFlow.app`.
6. Deletes system state files in `/Library/Application Support/PostureFlow`.

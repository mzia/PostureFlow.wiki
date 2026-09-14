# 🍏 PostureFlow Installation Guide: macOS

> **Official Installation & Uninstallation Guide for macOS 15 ("Sequoia") and macOS 14 ("Sonoma").**

---

## 📋 System Requirements & Target OS
* **Target Operating Systems:**
  * **macOS 15** (Sequoia - Apple Silicon arm64 & Intel x86_64)
  * **macOS 14** (Sonoma - Apple Silicon arm64 & Intel x86_64)
* **Architecture:** Universal (Apple Silicon `arm64` & Intel `x86_64`)
* **Privileges:** Root/Administrator privileges (`sudo`) required for privileged helper daemon and packet filter (`pfctl`) anchor management.
* **Toolchain (for source build):** Xcode 15.4+ or Xcode Command Line Tools (`xcode-select --install`), Swift 5.9+.

---

## 📦 Package Options
* **Disk Image Installer:** `dist/PostureFlow_1.0.0.dmg` (Standard macOS Drag-and-Drop Disk Image)
* **Distribution Archive:** `dist/postureflow_1.0.0_macos_universal.tar.gz` (Pre-built binary package)
* **Automated Installer Script:** `macos/install.sh`
* **Automated Uninstaller Script:** `macos/uninstall.sh`

---

## 🚀 Installation Instructions

### Option A: Drag-and-Drop DMG Installation (Recommended)

1. **Mount Disk Image:**
   Double-click `PostureFlow_1.0.0.dmg` (located in the repository under `dist/` or downloaded from Releases).
   
2. **Install to Applications:**
   Drag **PostureFlow.app** into the **Applications** folder shortcut in the finder window.

3. **Launch the Application:**
   Open **PostureFlow** from Spotlight (`Cmd + Space` -> type `PostureFlow`) or from your `/Applications` folder.
   > **Note on Gatekeeper:** On first launch, macOS may ask for confirmation to open an application downloaded from GitHub. Click **Open**.

4. **Grant Privileges & Register Background Helper:**
   * Click the PostureFlow shield icon in the top macOS Menu Bar.
   * Click the **Settings** icon (gear) -> Navigate to the **Security & Power** tab.
   * Under *Privileged Helper Tool*, click **Register Helper Tool**.
   * macOS will prompt with Touch ID or your administrator password:
     > *"PostureFlow" would like to add items that can run in the background. You can manage this in Login Items Settings.*
   * Once granted, the helper daemon (`com.postureflow.helper`) is permanently registered via Apple's native `SMAppService`, allowing seamless firewall (`pfctl`) and power management (`pmset`) without repeated sudo password prompts.

5. **(Optional) Enable Terminal CLI:**
   To use the `postureflow` CLI command directly in your shell:
   ```bash
   sudo ln -s /Applications/PostureFlow.app/Contents/MacOS/postureflow /usr/local/bin/postureflow
   ```

---

### Option B: Automated Script Installation (Terminal)

If you prefer installing via the command line or need automated headless deployment:
```bash
git clone https://github.com/mzia/PostureFlow.git
cd PostureFlow
sudo ./macos/install.sh
```

---

## ✅ Verifying Installation

1. **Verify Background Service:**
   ```bash
   sudo launchctl list | grep postureflow
   ```
   Should show the running service `io.github.mzia.postureflow.helper`.

2. **Verify CLI Status:**
   ```bash
   postureflow status
   ```
   Should display the active posture (e.g., `HOME`), active Packet Filter anchor rules, and power settings.

3. **Verify Packet Filter Anchor:**
   ```bash
   sudo pfctl -s Rules -a "postureflow/*"
   ```

4. **Launch Menu Bar App:**
   ```bash
   open -a PostureFlowMenuBar
   # Or run directly
   ./macos/.build/release/PostureFlowMenuBar
   ```
   A dynamic shield badge will appear in your macOS top menu bar showing live posture status.

---

## ⚙️ macOS Usage Quick Reference

```bash
# Switch postures dynamically
postureflow set home
postureflow set work
postureflow set dev
postureflow set travel

# View posture details and network state
postureflow status

# Query active security score
postureflow inspect
```

---

## 🗑️ Uninstallation Instructions

1. Open Terminal and navigate to the repository directory:
   ```bash
   cd PostureFlow
   sudo ./macos/uninstall.sh
   ```

### What Uninstallation Cleans:
1. Stops and unregisters the `launchd` daemon via `launchctl bootout`.
2. Removes `/Library/LaunchDaemons/io.github.mzia.postureflow.helper.plist`.
3. Removes `/Library/PrivilegedHelperTools/io.github.mzia.postureflow.helper`.
4. Flushes and cleans all PostureFlow packet filter rules via `pfctl -a "postureflow/*" -F all`.
5. Removes `/usr/local/bin/postureflow`.
6. Deletes system state files in `/Library/Application Support/PostureFlow`.

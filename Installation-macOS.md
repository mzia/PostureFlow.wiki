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
* **Distribution Archive:** `dist/postureflow_1.0.0_macos_universal.tar.gz` (Pre-built in repository)
* **Automated Installer Script:** `macos/install.sh`
* **Automated Uninstaller Script:** `macos/uninstall.sh`

---

## 🚀 Installation Instructions

### Option A: Automated Script Installation (Recommended)

1. Clone or pull the repository:
   ```bash
   git clone https://github.com/mzia/PostureFlow.git
   cd PostureFlow
   ```

2. Run the automated macOS installer with `sudo`:
   ```bash
   sudo ./macos/install.sh
   ```

3. What the installer performs:
   * Compiles or installs the release binaries (`postureflow`, `PostureFlowMenuBar`, `PostureFlowHelper`).
   * Deploys the CLI to `/usr/local/bin/postureflow`.
   * Installs the Privileged Helper Tool to `/Library/PrivilegedHelperTools/io.github.mzia.postureflow.helper`.
   * Deploys and registers the `launchd` system daemon configuration at `/Library/LaunchDaemons/io.github.mzia.postureflow.helper.plist`.
   * Bootstraps the background daemon using `launchctl bootstrap system`.
   * Initializes system state at `/Library/Application Support/PostureFlow/state` (defaults to `home`).

---

### Option B: Distribution Archive Extraction

1. Extract the release archive:
   ```bash
   tar -xzvf dist/postureflow_1.0.0_macos_universal.tar.gz
   cd macos
   ```

2. Run the installer script:
   ```bash
   sudo ./install.sh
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

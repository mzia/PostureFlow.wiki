# 🐧 PostureFlow Installation Guide: Ubuntu & Pop!_OS

> **Official Installation & Uninstallation Guide for Ubuntu 24.04 LTS ("Noble Numbat") and Pop!_OS 24.04 LTS (COSMIC Desktop).**

---

## 📋 System Requirements & Target OS
* **Target Operating Systems:**
  * **Ubuntu 24.04 LTS** (Noble Numbat - x86_64)
  * **Pop!_OS 24.04 LTS** (COSMIC Desktop Environment - x86_64)
* **Architecture:** `x86_64` (amd64)
* **Dependencies (resolved automatically by APT):**
  * `ufw` (Uncomplicated Firewall)
  * `dbus` / `libdbus-1-3`
  * `libayatana-appindicator3-1`
  * `system76-power` or `power-profiles-daemon`

---

## 📦 Package Options
* **Debian Package:** `dist/postureflow_1.0.1_amd64.deb` (Pre-built in repository)
* **Automated Source Installer:** `install.sh`

---

## 🚀 Installation Instructions

### Option A: Standard Debian Package Installation (Recommended)

1. Clone or pull the repository:
   ```bash
   git clone https://github.com/mzia/PostureFlow.git
   cd PostureFlow
   ```

2. Install the `.deb` package using `apt`:
   ```bash
   sudo apt update
   sudo apt install -y ./dist/postureflow_1.0.1_amd64.deb
   ```
   > `apt` automatically installs all required runtime libraries and systemd units.

3. Enable and start the user applet for your desktop session:
   ```bash
   systemctl --user daemon-reload
   systemctl --user enable --now postureflow-applet.service
   ```

---

### Option B: Automated Script Installation

If you are compiling from source or running on a fresh development machine:
```bash
git clone https://github.com/mzia/PostureFlow.git
cd PostureFlow
sudo ./install.sh
```

---

## ✅ Verifying Installation

1. **Verify System Daemon Status:**
   ```bash
   sudo systemctl status postureflow-daemon.service
   ```
   Should display `active (running)`.

2. **Verify Desktop Tray / Applet:**
   ```bash
   systemctl --user status postureflow-applet.service
   ```
   A colored shield badge will appear in your top panel / COSMIC tray indicating the current posture:
   * 🏠 **Green Shield:** Home
   * 💼 **Blue Shield:** Work
   * 💻 **Cyan Shield:** Dev
   * ✈️ **Orange Shield:** Travel

3. **Check CLI Posture Report:**
   ```bash
   postureflow status
   ```

4. **Launch Security Cockpit GUI:**
   ```bash
   postureflow-gui
   ```

---

## ⚙️ Usage Quick Reference

```bash
# Switch postures manually
postureflow set home
postureflow set work
postureflow set dev
postureflow set travel

# View active system report and hardware tuning
postureflow status

# Inspect open network ports and posture security score
postureflow inspect
```

---

## 🗑️ Uninstallation Instructions

### Option A: Clean Removal via APT
```bash
# Remove package and purge configuration/state files
sudo apt remove --purge -y postureflow

# Reload user systemd manager
systemctl --user daemon-reload
```

### Option B: Automated Uninstallation Script
```bash
cd PostureFlow
sudo ./uninstall.sh
```

### What Uninstallation Cleans:
1. Stops and disables `postureflow-daemon.service` and `postureflow-applet.service`.
2. Restores UFW firewall to default state.
3. Removes `/etc/postureflow-state`, `/etc/sysctl.d/99-postureflow.conf`, and `/etc/security/limits.d/99-postureflow.conf`.
4. Restores CPU Energy Performance Preference (EPP) to factory `balance_performance`.
5. Re-enables Bluetooth radio and unblocks USB device authorization.

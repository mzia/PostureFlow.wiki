# 🪟 PostureFlow Installation Guide: Windows 11

> **Official Installation & Uninstallation Guide for Windows 11 (24H2 / 23H2 x86_64).**

---

## 📋 System Requirements & Target OS
* **Target Operating Systems:**
  * **Windows 11** (Version 24H2 / 23H2 x86_64)
  * **Windows 10** (Version 22H2+ x86_64)
* **Architecture:** `x86_64` (amd64)
* **PowerShell Version:** 5.1+ or PowerShell 7+
* **Privileges:** Administrator privileges required for installation and perimeter firewall management.

---

## 📦 Package Options
* **Distribution Archive:** `dist/postureflow_1.0.0_windows_x64.zip` (Pre-built in repository)
* **Automated Installer Script:** `windows/install.ps1`
* **WiX Toolset MSI Installer:** `windows/installer/PostureFlow.wxs`

---

## 🚀 Installation Instructions

### Option A: Automated PowerShell Installation (Recommended)

1. Open **PowerShell as Administrator**:
   * Press `Win + X` and select **Terminal (Admin)** or **Windows PowerShell (Admin)**.

2. Clone or download the repository:
   ```powershell
   git clone https://github.com/mzia/PostureFlow.git
   cd PostureFlow
   ```

3. Run the automated installer:
   ```powershell
   .\windows\install.ps1
   ```

4. What the installer performs:
   * Copies binaries to `C:\Program Files\PostureFlow\`.
   * Adds `C:\Program Files\PostureFlow` to the Machine `PATH`.
   * Creates a **PostureFlow Cockpit** shortcut in the Windows Start Menu.
   * Establishes baseline Windows Defender Firewall anti-lockout rules (preserving RDP `3389/tcp` and localhost).
   * Initializes system state at `C:\ProgramData\PostureFlow\state`.

---

### Option B: Archive Extraction & Manual Installation

1. Unzip the distribution package:
   ```powershell
   Expand-Archive -Path dist\postureflow_1.0.0_windows_x64.zip -DestinationPath C:\Temp\PostureFlow
   cd C:\Temp\PostureFlow\windows-x64
   ```

2. Execute `install.ps1` with Administrator privileges:
   ```powershell
   .\install.ps1
   ```

---

## ✅ Verifying Installation

1. **Verify CLI Operation:**
   Open a new Windows Terminal window and execute:
   ```powershell
   postureflow status
   ```
   Output will display the active posture, Windows Defender Firewall status, and active powercfg scheme.

2. **Launch Security Cockpit GUI:**
   ```powershell
   postureflow-gui.exe
   ```
   Alternatively, search for **PostureFlow Cockpit** in the Windows Start Menu.

3. **Verify Windows Defender Firewall Rules:**
   ```powershell
   Get-NetFirewallRule -DisplayName "PostureFlow*" | Format-Table DisplayName, Direction, Action
   ```

---

## ⚙️ Windows Usage Quick Reference

```powershell
# Change system security postures
postureflow set home
postureflow set work
postureflow set dev
postureflow set travel

# View posture details and system status
postureflow status

# Launch the visual Cockpit
postureflow-gui
```

---

## 🗑️ Uninstallation Instructions

1. Open **PowerShell as Administrator**.
2. Navigate to the repository directory or extraction folder:
   ```powershell
   cd PostureFlow\windows
   .\uninstall.ps1
   ```

### What Uninstallation Cleans:
1. Gracefully stops all running `postureflow-gui.exe` and `postureflow-daemon.exe` processes.
2. Removes all managed `PostureFlow-*` rules from Windows Defender Firewall.
3. Cleans the Machine `PATH` environment variable.
4. Removes Start Menu shortcuts.
5. Deletes `C:\Program Files\PostureFlow\` and `C:\ProgramData\PostureFlow\`.

# 🌊 Welcome to the PostureFlow Wiki

Welcome to the official **PostureFlow** Wiki! Here you will find project tracking, in-depth architectural guides, operational runbooks, and developer documentation for the Pop!_OS and Linux security posture, power, and workflow orchestrator.

---

## 🧭 Wiki Directory

* **[[Project-Roadmap]]** — Comprehensive phase-by-phase development roadmap, milestones, completed deliverables, and upcoming features.
* **[[macOS-Implementation]]** — In-depth architectural specification, Swift 6 implementation, Packet Filter (`pfctl`) anchoring, and Apple Silicon power management guide.
* **[Repository README](https://github.com/mzia/PostureFlow#readme)** — Quick start, installation options, profiles reference, and hardware features.
* **[System Architecture](https://github.com/mzia/PostureFlow#-system-design--architecture)** — Deep architectural layers, Mermaid diagrams, D-Bus API specifications, and Polkit security boundaries.

---

## 📦 Installation & Deployment Guides

* **[[Installation-Ubuntu-PopOS]]** — Official Debian package (`.deb`) and automated script installation/uninstallation guide for **Ubuntu 24.04 LTS** and **Pop!_OS 24.04 LTS (COSMIC)**.
* **[[Installation-Windows-11]]** — Official automated PowerShell installation and uninstallation guide for **Windows 11 (24H2 / 23H2 x86_64)**.
* **[[Installation-macOS]]** — Official universal package installation and uninstallation guide for **macOS 27**, **macOS 15 Sequoia**, and **macOS 14 Sonoma** (Apple Silicon & Intel).


---

## 🚀 System Highlights

* **Autonomous Context Engines:** Real-time NetworkManager-aware Auto-Flow switching and zero-overhead process-triggered dynamic profile boosts with automatic baseline restoration.
* **Security Cockpit & Port Inspector:** Real-time listening socket auditor, PID/process resolution, interface exposure tagging, and 100-point security posture scoring.
* **Hardware & Peripheral Orchestration:** Dynamic CPU Energy Performance Preference (EPP) scaling, kernel BadUSB lockdown defense (`authorized_default = 0`), and Bluetooth radio stealth.
* **Multi-Tier Presentation:** Pop!_OS COSMIC Panel Applet (`StatusNotifierItem`), Floating Settings GUI (`egui`/`eframe`), and instant terminal CLI with tab-completions.

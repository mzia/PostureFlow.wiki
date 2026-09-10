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
| **8** | **Circadian & Scheduled Flow** | ⏳ **In Progress** | Time-of-day / calendar posture shifts, night wind-down, battery-critical emergency power fallback |
| **9** | **Enterprise Fleet Sync & Telemetry** | 🔮 *Planned* | Remote posture attestation, fleet compliance reports, WireGuard/Tailscale posture sync |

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

### ✅ Phase 3: Desktop Top Bar & COSMIC Panel Applet
* **StatusNotifierItem Integration:** Native system tray applet (`postureflow-applet`) rendering high-DPI symbolic icons matching active desktop theme colors.
* **`DBusMenu` Popover:** Instant one-click profile switcher, power status display, and direct settings launcher.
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

---

## ⏳ Upcoming Initiatives

### ⏳ Phase 8: Circadian & Scheduled Flow
* [ ] **Circadian Schedule Engine:** Time-of-day automation rules (e.g., auto-switch to `Work` at 09:00, switch to `Home` at 18:00, enable `Secure` overnight).
* [ ] **Calendar & Meeting Integration:** Detect scheduled video calls or calendar blocks to silence non-critical notifications and optimize CPU EPP for battery efficiency.
* [ ] **Battery-Critical Emergency Fallback:** Automatically transition to maximum stealth and battery preservation (`power` EPP, aggressive display lock, radios down) when battery drops below 15%.

### 🔮 Phase 9: Enterprise Fleet Sync & Attestation
* [ ] **Remote Attestation:** Cryptographically signed security posture reports for enterprise MDM and compliance verification.
* [ ] **Tailscale / WireGuard Policy Sync:** Dynamic firewall rules synchronized with VPN mesh node access lists.
* [ ] **Unified Fleet Deployments:** Export and deploy hardened organizational postures across fleets of developer workstations.

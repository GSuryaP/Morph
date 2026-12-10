# Morph — Context-Aware Personalisation & Companion Ecosystem

> **Your devices. Your preferences. One adaptive ecosystem.**

Morph is a cross-platform, offline-first personalisation and companion-device application for **Android**, **Ubuntu Linux**, and **Web**. It pairs an adaptive Flutter client (customisable dashboard, Material 3 Theme Studio, context-aware profiles, and Trigger–Condition–Action rules) with an **Android Companion Device Manager (CDM)** Kotlin bridge and a **Python Linux Companion Agent** (mDNS, BlueZ, PIN-authenticated WebSockets, and GNOME theme sync).

---

## Screenshots

| Desktop Dashboard | Mobile Dashboard |
|---|---|
| ![Desktop Dashboard](assets/dashboard_desktop.png) | ![Mobile Dashboard](assets/dashboard_mobile.png) |

| Context Profiles | Theme Studio |
|---|---|
| ![Context Profiles](assets/profiles_desktop.png) | ![Theme Studio](assets/theme_studio_desktop.png) |

| Live Companion Pairing & GNOME Theme Sync | Automation Studio |
|---|---|
| ![Companion Paired GNOME Sync](assets/companion_paired_gnome_sync.png) | ![Automation Studio](assets/automations_desktop.png) |

---

## Architecture

```mermaid
flowchart LR
    Client["Flutter Client\n(Android / Linux / Web)"] -->|Platform Channels| CDM["Android CDM\n(Kotlin + CompanionDeviceService)"]
    Client -->|LAN WebSocket + PIN Auth| Agent["Python Linux Agent\n(Ubuntu)"]
    Agent -->|zeroconf| MDNS["mDNS (_morph._tcp.local.)"]
    Agent -->|gsettings| GNOME["GNOME Theme Sync"]
    Agent -->|bluetoothctl / BlueZ| BT["Bluetooth Adapter"]
```

---

## Key Features

- **Customisable Dashboard**: Toggleable Clock, Pomodoro Focus Timer, persistent Tasks & Quick Notes, local Open-Meteo Weather (free, no API key), and Platform Capability status.
- **Theme Studio**: Light, Dark, AMOLED, and System modes, custom accent palette, adjustable card corner radius, reduced-motion toggle, and JSON theme export.
- **Context-Aware Profiles**: 8 built-in profiles (*Developer, Study, Work, Personal, Entertainment, Gaming, Travel, Sleep*) plus custom user profiles that dynamically adapt theme accents and visible widgets.
- **Automation Studio**: Trigger–Condition–Action rule evaluator (`AND`/`OR` conditions, cooldowns) with an interactive rule simulator.
- **Android CDM & Linux Companion Agent**:
  - Native Kotlin `CompanionDeviceManager` + `CompanionDeviceService` presence listener (`apps/morph_app/android`).
  - Python companion agent (`agents/linux_agent`) with `_morph._tcp.local.` mDNS advertisement, 6-digit PIN pairing, constant-time token verification, nonce/timestamp replay protection, and allowlisted GNOME `gsettings` theme control.

---

## Repository Structure

```text
morph/
├── apps/morph_app/          # Flutter client (Android, Linux, Web)
├── packages/
│   ├── morph_core/          # Domain models, feature flags, profile presets
│   ├── morph_protocol/      # Versioned JSON protocol v1
│   ├── morph_automation/    # Trigger-Condition-Action evaluator
│   ├── morph_design_system/ # Material 3 & AMOLED theme builder
│   └── morph_platform/      # Platform capability & Android CDM channel client
├── agents/linux_agent/      # Python Linux companion agent + pytest suite
├── docs/                    # Architecture, checklist, platform limitations
└── .github/workflows/ci.yml # Automated Dart, Flutter & Python CI
```

---

## Quick Start

### 1. Run the Linux Companion Agent
```bash
cd agents/linux_agent
uv venv .venv && source .venv/bin/activate
uv pip install -e ".[dev]"
pytest -v
python -m morph_agent.main
```

### 2. Run the Flutter App
```bash
cd apps/morph_app
flutter pub get
flutter run -d linux   # or: flutter run -d chrome, or flutter run (Android)
```

### 3. Run All Tests
```bash
(cd packages/morph_protocol && dart test)
(cd packages/morph_automation && dart test)
(cd apps/morph_app && flutter test)
(cd agents/linux_agent && .venv/bin/pytest -v)
```

---

## Security & Privacy

- **100% Offline-First**: Runs on local Wi-Fi/LAN with zero mandatory cloud accounts or paid APIs.
- **Authenticated LAN Transport**: Explicit 6-digit PIN pairing, constant-time token checks, and nonce/timestamp replay protection.
- **No Unrestricted Shell**: Remote commands are validated against an explicit allowlist (`agent.ping`, `system.theme.get`, `system.theme.set`).

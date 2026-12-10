# Morph Technical Architecture (Phase 1)

## 1. Architectural Principles
- **Modular & Event-Driven**: Domain logic lives in pure Dart packages (`morph_core`, `morph_protocol`, `morph_automation`), decoupled from Flutter UI (`apps/morph_app`) and OS integrations (`morph_platform`, `agents/linux_agent`).
- **Offline-First**: Local persistence (Drift/SQLite on native, IndexedDB/WASM on web) and LAN transport (mDNS + authenticated WebSockets) operate with zero cloud dependency.
- **Separation of Association vs. Transport**: Android Companion Device Manager (CDM) handles user-approved device association and presence callbacks (`CompanionDeviceService`), while actual data/event transport uses authenticated WebSockets over LAN (with optional BLE/Bluetooth fallback).

## 2. Layer Breakdown

### Presentation Layer (`apps/morph_app`)
- **State**: Riverpod (`flutter_riverpod`)
- **Routing**: GoRouter (`go_router`) with responsive navigation:
  - Compact/Mobile (`< 720dp`): Bottom `NavigationBar` (Home, Profiles, Devices, Automations, Settings)
  - Medium/Desktop/Web (`>= 720dp`): Collapsible `NavigationRail` + full workspace routes
- **Design System**: `morph_design_system` (Material 3, dynamic accent seeds, light/dark/AMOLED themes, accessible contrast).

### Shared Packages (`packages/`)
- `morph_core`: Entities (`MorphDevice`, `MorphProfile`, `ThemeConfig`, `FeatureFlags`), profile presets, local repository interfaces.
- `morph_protocol`: Versioned JSON message envelope (`v1`), pairing handshake payloads, HMAC/token verification helpers, heartbeat & presence events.
- `morph_automation`: Versioned Trigger–Condition–Action rule models (`AND`/`OR` condition trees, cooldowns, loop prevention) and rule evaluator.
- `morph_platform`: `CompanionPlatformAdapter` interface, `MethodChannel`/`EventChannel` client for Android CDM, capability detection, and graceful web/desktop fallbacks.

### Platform Integration & Companion Agent
- **Android (`apps/morph_app/android`)**:
  - `MorphCdmManager.kt`: Wraps `CompanionDeviceManager` (`associate()`, `disassociate()`, `associations`, `startObservingDevicePresence()`).
  - `MorphCompanionService.kt`: `CompanionDeviceService` subclass emitting `onDeviceAppeared` / `onDeviceDisappeared` events to Flutter via `EventChannel`.
  - Handles Android API 26+ (CDM), API 31+ (Bluetooth permissions), API 33+ (`AssociationRequest` / `AssociationInfo` & `startObservingDevicePresence` changes).
- **Linux Agent (`agents/linux_agent`)**:
  - `bluetooth/`: BlueZ D-Bus monitor for adapter status, paired/connected devices, and presence changes.
  - `discovery/`: mDNS advertiser (`_morph._tcp.local.`) via `zeroconf`.
  - `communication/`: Authenticated `websockets` server with QR/PIN pairing, session tokens, replay-resistant nonces, and heartbeats.
  - `system/`: GNOME `gsettings` integration (read/set color-scheme, accent/theme metadata) and strict command allowlist (no arbitrary shell).


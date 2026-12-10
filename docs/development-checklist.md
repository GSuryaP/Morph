# Morph Development Checklist

## Phase 1 — Foundation and Feasibility (Current)
- [x] Inspect Ubuntu development environment and hardware capabilities (Bluetooth `hci0`, BlueZ, GNOME `gsettings`, Python 3.14, OpenJDK 17)
- [x] Initialize modular monorepo structure (`apps/`, `packages/`, `agents/`, `docs/`, `scripts/`)
- [x] Define architecture, protocol v1, automation schema, and platform limitations
- [x] Scaffold shared Dart packages (`morph_core`, `morph_protocol`, `morph_automation`, `morph_design_system`, `morph_platform`)
- [x] Scaffold Flutter app (`apps/morph_app`) with Material 3, Riverpod, GoRouter, responsive navigation, and feature flags
- [x] Implement Android CDM Kotlin prototype (`MorphCdmManager`, `MorphCompanionService`, `MainActivity` channels)
- [x] Implement Linux Companion Agent (`agents/linux_agent`: BlueZ D-Bus, mDNS, authenticated WebSocket, GNOME gsettings, command allowlist)
- [x] Verify Linux Companion Agent with `pytest` (pairing, auth, allowlist, mDNS/WS round-trip, BlueZ/GNOME probes)
- [x] Install Flutter SDK & Android SDK on host and run `dart test` / `flutter test` (`morph_protocol`, `morph_automation`, `morph_app` all passing)
- [ ] Run end-to-end Android CDM hardware association on a physical Android device

## Phase 2 — Personalisation MVP
- [ ] Customisable drag-and-drop / resizable dashboard
- [ ] Theme Studio (light, dark, AMOLED, accents, presets, import/export)
- [ ] Context-aware profile creation, editing, and manual switching
- [ ] Drift/SQLite & Web WASM local persistence

## Phase 3 — Companion Ecosystem
- [ ] End-to-end Android CDM hardware association test with Ubuntu laptop
- [ ] QR code pairing UI in Flutter + Linux agent
- [ ] Companion Device Hub UI & live presence status

## Phase 4 — Automation Engine
- [ ] Visual Trigger–Condition–Action builder
- [ ] Background rule evaluation & execution history
- [ ] Conflict & loop prevention tests

## Phase 5 — Cross-Device Features
- [ ] Universal Share Hub & manual clipboard sync
- [ ] File transfer over authenticated WebSocket
- [ ] Desktop Workspace Manager & Focus timer sync
- [ ] Optional Android NotificationListenerService mirroring

## Phase 6 — Cloud and Intelligence
- [ ] Optional Supabase auth & incremental sync
- [ ] Local statistical routine recommendations
- [ ] Personal analytics dashboard

## Phase 7 — Deployment and Expansion
- [ ] Signed Android release APK
- [ ] Linux AppImage / `.deb` packaging
- [ ] Cloudflare Pages PWA deployment
- [ ] GitHub Actions CI/CD


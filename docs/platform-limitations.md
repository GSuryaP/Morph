# Platform Limitations & Feasibility Notes

## Android Companion Device Manager (CDM)
1. **Association ≠ Connection**: CDM only establishes a user-approved OS association and optional presence wakeups (`CompanionDeviceService`). It does **not** open a socket, transfer files, or read battery percentages on its own.
2. **API Level Differences**:
   - **Android 8.0 (API 26)**: Base `CompanionDeviceManager.associate()` introduced.
   - **Android 12 (API 31)**: `BLUETOOTH_SCAN` and `BLUETOOTH_CONNECT` runtime permissions required for Bluetooth discovery/presence; `startObservingDevicePresence()` introduced.
   - **Android 13 (API 33+)**: `AssociationInfo` replaces raw MAC strings in `associations` / `onDeviceAppeared(AssociationInfo)`; `REQUEST_COMPANION_RUN_IN_BACKGROUND` and `REQUEST_OBSERVE_COMPANION_DEVICE_PRESENCE` apply.
3. **Presence Reliability**: Some OEMs aggressively throttle background services or BLE advertisements. Morph provides a local-network mDNS + WebSocket heartbeat fallback when CDM presence is unavailable.
4. **Clipboard & Notifications**: Background clipboard reads are restricted on Android 10+; Morph uses explicit Share sheets / user-initiated paste. Notification mirroring requires explicit `NotificationListenerService` user consent.

## Ubuntu Linux Desktop
1. **Wayland Restrictions**: Ubuntu 24.04/26.04 defaults to Wayland. Arbitrary global window positioning and global keylogging are intentionally restricted by Wayland. Workspace restoration launches apps/URLs and applies GNOME `gsettings` rather than forcing X11 window coordinates.
2. **GNOME / D-Bus**: Theme switching (`org.gnome.desktop.interface color-scheme`) works natively via `gsettings` without root privileges.
3. **BlueZ**: Requires `bluetooth.service` running and a local Bluetooth adapter (`hci0` verified present on host).

## Web / PWA
1. **No Raw Sockets or mDNS**: Browsers cannot bind mDNS or raw TCP sockets. Web clients connect over `ws://` / `wss://` to a known local/relay endpoint or pair via manual/QR host URL.
2. **No CDM or System Theme Control**: Web uses browser APIs (`matchMedia`, `IndexedDB`, `Clipboard API` on user gesture) and gracefully marks OS-level features as unsupported.


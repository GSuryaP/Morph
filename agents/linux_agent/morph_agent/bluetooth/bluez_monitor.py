"""BlueZ adapter and device presence probe for Ubuntu Linux."""

from __future__ import annotations

import shutil
import subprocess
from dataclasses import dataclass


@dataclass(frozen=True)
class BluetoothDeviceSummary:
    mac_address: str
    name: str
    connected: bool


def has_bluetoothctl() -> bool:
    return shutil.which("bluetoothctl") is not None


def get_controller_info() -> str | None:
    if not has_bluetoothctl():
        return None
    proc = subprocess.run(
        ["bluetoothctl", "list"],
        capture_output=True,
        text=True,
        timeout=5,
        check=False,
    )
    if proc.returncode != 0:
        return None
    return proc.stdout.strip() or None


def list_paired_devices() -> list[BluetoothDeviceSummary]:
    if not has_bluetoothctl():
        return []
    proc = subprocess.run(
        ["bluetoothctl", "devices", "Paired"],
        capture_output=True,
        text=True,
        timeout=5,
        check=False,
    )
    if proc.returncode != 0:
        return []

    devices: list[BluetoothDeviceSummary] = []
    for line in proc.stdout.splitlines():
        parts = line.strip().split(maxsplit=2)
        if len(parts) >= 3 and parts[0] == "Device":
            mac, name = parts[1], parts[2]
            devices.append(
                BluetoothDeviceSummary(
                    mac_address=mac,
                    name=name,
                    connected=_is_device_connected(mac),
                )
            )
    return devices


def _is_device_connected(mac_address: str) -> bool:
    proc = subprocess.run(
        ["bluetoothctl", "info", mac_address],
        capture_output=True,
        text=True,
        timeout=5,
        check=False,
    )
    return "Connected: yes" in proc.stdout


"""GNOME desktop integration and strict command allowlist."""

from __future__ import annotations

import shutil
import subprocess
from dataclasses import dataclass


@dataclass(frozen=True)
class CommandResult:
    ok: bool
    message: str
    data: dict[str, str] | None = None


ALLOWED_COLOR_SCHEMES = {"default", "prefer-dark", "prefer-light"}


def get_gnome_color_scheme() -> str | None:
    if shutil.which("gsettings") is None:
        return None
    proc = subprocess.run(
        ["gsettings", "get", "org.gnome.desktop.interface", "color-scheme"],
        capture_output=True,
        text=True,
        timeout=5,
        check=False,
    )
    if proc.returncode != 0:
        return None
    return proc.stdout.strip().strip("'")


def set_gnome_color_scheme(scheme: str) -> CommandResult:
    if scheme not in ALLOWED_COLOR_SCHEMES:
        return CommandResult(ok=False, message=f"Unsupported color scheme: {scheme}")
    if shutil.which("gsettings") is None:
        return CommandResult(ok=False, message="gsettings not available on this host")
    proc = subprocess.run(
        ["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", scheme],
        capture_output=True,
        text=True,
        timeout=5,
        check=False,
    )
    if proc.returncode != 0:
        return CommandResult(ok=False, message=proc.stderr.strip() or "gsettings failed")
    return CommandResult(ok=True, message=f"Applied GNOME color-scheme={scheme}")


def execute_allowlisted_command(command: str, args: dict[str, str] | None = None) -> CommandResult:
    """Executes only explicitly allowlisted desktop actions. Never invokes a shell."""
    args = args or {}
    if command == "system.theme.get":
        scheme = get_gnome_color_scheme()
        return CommandResult(
            ok=scheme is not None,
            message="ok" if scheme is not None else "gsettings unavailable",
            data={"color_scheme": scheme or "unknown"},
        )
    if command == "system.theme.set":
        return set_gnome_color_scheme(args.get("color_scheme", ""))
    if command == "agent.ping":
        return CommandResult(ok=True, message="pong")
    return CommandResult(ok=False, message=f"Command rejected by allowlist: {command}")


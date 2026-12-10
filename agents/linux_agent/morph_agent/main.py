"""CLI entry point for the Morph Linux Companion Agent."""

from __future__ import annotations

import asyncio
import os
import socket

from morph_agent.bluetooth.bluez_monitor import get_controller_info
from morph_agent.communication.ws_server import MorphWebSocketServer
from morph_agent.discovery.mdns_advertiser import MdnsAdvertiser
from morph_agent.security.pairing import PairingManager
from morph_agent.system.gnome_adapter import get_gnome_color_scheme


async def run_agent() -> None:
    host = os.environ.get("MORPH_AGENT_HOST", "0.0.0.0")
    port = int(os.environ.get("MORPH_AGENT_PORT", "8765"))
    agent_id = os.environ.get("MORPH_DEVICE_ID") or f"linux-{socket.gethostname()}"
    agent_name = os.environ.get("MORPH_AGENT_NAME", f"Morph ({socket.gethostname()})")

    pairing = PairingManager()
    server = MorphWebSocketServer(agent_id=agent_id, pairing_manager=pairing)
    bound_port = await server.start(host=host, port=port)

    advertiser = MdnsAdvertiser(device_id=agent_id, device_name=agent_name, port=bound_port)
    await advertiser.start()

    print(f"=== {agent_name} ===")
    print(f"Agent ID      : {agent_id}")
    print(f"WebSocket     : ws://{host}:{bound_port}")
    print(f"Pairing PIN   : {pairing.pairing_pin}")
    print(f"GNOME Theme   : {get_gnome_color_scheme() or 'unavailable'}")
    print(f"BlueZ Adapter : {get_controller_info() or 'unavailable'}")
    print("Press Ctrl+C to stop.")

    try:
        await asyncio.Future()
    except (KeyboardInterrupt, asyncio.CancelledError):
        pass
    finally:
        await advertiser.stop()
        await server.stop()


def main() -> None:
    try:
        asyncio.run(run_agent())
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()


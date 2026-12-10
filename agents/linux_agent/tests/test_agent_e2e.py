"""Tests for pairing, replay protection, allowlist, and WebSocket server."""

from __future__ import annotations

import json
import time

import websockets

from morph_agent.communication.ws_server import MorphWebSocketServer
from morph_agent.discovery.mdns_advertiser import MdnsAdvertiser
from morph_agent.security.pairing import PairingManager
from morph_agent.system.gnome_adapter import (
    execute_allowlisted_command,
    get_gnome_color_scheme,
)


def _msg(msg_type: str, device_id: str, nonce: str, payload: dict) -> str:
    return json.dumps(
        {
            "version": 1,
            "type": msg_type,
            "device_id": device_id,
            "timestamp_ms": int(time.time() * 1000),
            "nonce": nonce,
            "payload": payload,
        }
    )


def test_pairing_and_replay_protection() -> None:
    pm = PairingManager(pairing_pin="123456")
    assert pm.verify_and_pair("phone-1", "Pixel", "000000") is None

    trusted = pm.verify_and_pair("phone-1", "Pixel", "123456")
    assert trusted is not None
    assert pm.is_trusted("phone-1", trusted.token)
    assert not pm.is_trusted("phone-1", "wrong-token")

    now_ms = int(time.time() * 1000)
    assert pm.check_replay("phone-1", "n1", now_ms)
    assert not pm.check_replay("phone-1", "n1", now_ms)  # replay rejected
    assert not pm.check_replay("phone-1", "n2", now_ms - 999_999)  # stale rejected


def test_command_allowlist_rejects_arbitrary_commands() -> None:
    bad = execute_allowlisted_command("rm -rf /")
    assert not bad.ok
    assert "allowlist" in bad.message.lower()

    ping = execute_allowlisted_command("agent.ping")
    assert ping.ok
    assert ping.message == "pong"


def test_gnome_theme_query() -> None:
    scheme = get_gnome_color_scheme()
    assert scheme in {None, "default", "prefer-dark", "prefer-light"}


async def test_websocket_pair_heartbeat_and_command_roundtrip() -> None:
    pm = PairingManager(pairing_pin="654321")
    server = MorphWebSocketServer(agent_id="linux-test", pairing_manager=pm)
    port = await server.start(host="127.0.0.1", port=0)

    try:
        async with websockets.connect(f"ws://127.0.0.1:{port}") as ws:
            # 1. Unauthenticated heartbeat should fail
            await ws.send(_msg("heartbeat", "android-1", "n1", {}))
            unauth = json.loads(await ws.recv())
            assert unauth["type"] == "error"

            # 2. Pair with valid PIN
            await ws.send(
                _msg(
                    "pair.request",
                    "android-1",
                    "n2",
                    {"device_name": "Test Phone", "pairing_pin": "654321"},
                )
            )
            ack = json.loads(await ws.recv())
            assert ack["type"] == "pair.ack"
            assert ack["payload"]["accepted"] is True
            token = ack["payload"]["token"]

            # 3. Authenticated heartbeat
            await ws.send(_msg("heartbeat", "android-1", "n3", {"token": token}))
            hb = json.loads(await ws.recv())
            assert hb["type"] == "heartbeat"
            assert hb["payload"]["status"] == "alive"

            # 4. Allowlisted command
            await ws.send(
                _msg(
                    "command.execute",
                    "android-1",
                    "n4",
                    {"token": token, "command": "agent.ping"},
                )
            )
            cmd_res = json.loads(await ws.recv())
            assert cmd_res["type"] == "command.result"
            assert cmd_res["payload"]["ok"] is True
            assert cmd_res["payload"]["message"] == "pong"
    finally:
        await server.stop()


async def test_mdns_advertiser_runs_inside_asyncio() -> None:
    adv = MdnsAdvertiser(device_id="linux-test", device_name="Morph Test", port=8765)
    await adv.start()
    await adv.stop()


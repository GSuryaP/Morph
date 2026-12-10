"""Authenticated WebSocket server for Morph companion communication."""

from __future__ import annotations

import json
import secrets
import time
from typing import Any

import websockets
from websockets.asyncio.server import Server, ServerConnection

from morph_agent.security.pairing import PairingManager
from morph_agent.system.gnome_adapter import execute_allowlisted_command


class MorphWebSocketServer:
    def __init__(self, agent_id: str, pairing_manager: PairingManager) -> None:
        self.agent_id = agent_id
        self.pairing = pairing_manager
        self._server: Server | None = None
        self.port: int = 0

    async def start(self, host: str = "127.0.0.1", port: int = 8765) -> int:
        self._server = await websockets.serve(self._handle_connection, host, port)
        sockets = self._server.sockets
        self.port = sockets[0].getsockname()[1] if sockets else port
        return self.port

    async def stop(self) -> None:
        if self._server is not None:
            self._server.close()
            await self._server.wait_closed()
            self._server = None

    async def _handle_connection(self, ws: ServerConnection) -> None:
        async for raw in ws:
            response = self._process_raw_message(str(raw))
            await ws.send(json.dumps(response))

    def _process_raw_message(self, raw: str) -> dict[str, Any]:
        try:
            msg = json.loads(raw)
        except json.JSONDecodeError:
            return self._envelope("error", {"message": "Invalid JSON"})

        msg_type = msg.get("type", "")
        device_id = str(msg.get("device_id", ""))
        nonce = str(msg.get("nonce", ""))
        timestamp_ms = int(msg.get("timestamp_ms", 0))
        payload = msg.get("payload") or {}

        if not device_id or not nonce:
            return self._envelope("error", {"message": "Missing device_id or nonce"})

        if not self.pairing.check_replay(device_id, nonce, timestamp_ms):
            return self._envelope("error", {"message": "Stale or replayed message"})

        if msg_type == "pair.request":
            pin = str(payload.get("pairing_pin", ""))
            name = str(payload.get("device_name", device_id))
            record = self.pairing.verify_and_pair(device_id, name, pin)
            if record is None:
                return self._envelope("pair.ack", {"accepted": False, "reason": "Invalid PIN"})
            return self._envelope(
                "pair.ack",
                {"accepted": True, "token": record.token, "agent_id": self.agent_id},
            )

        token = str(payload.get("token", ""))
        if not self.pairing.is_trusted(device_id, token):
            return self._envelope("error", {"message": "Unauthorised device or token"})

        if msg_type == "heartbeat":
            return self._envelope("heartbeat", {"status": "alive", "agent_id": self.agent_id})

        if msg_type == "command.execute":
            command = str(payload.get("command", ""))
            args = payload.get("args") if isinstance(payload.get("args"), dict) else {}
            res = execute_allowlisted_command(command, {str(k): str(v) for k, v in args.items()})
            return self._envelope(
                "command.result",
                {"ok": res.ok, "message": res.message, "data": res.data or {}},
            )

        return self._envelope("error", {"message": f"Unsupported message type: {msg_type}"})

    def _envelope(self, msg_type: str, payload: dict[str, Any]) -> dict[str, Any]:
        return {
            "version": 1,
            "type": msg_type,
            "device_id": self.agent_id,
            "timestamp_ms": int(time.time() * 1000),
            "nonce": secrets.token_hex(8),
            "payload": payload,
        }


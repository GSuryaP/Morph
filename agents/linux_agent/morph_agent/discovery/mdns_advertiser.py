"""mDNS (_morph._tcp.local.) service advertiser for LAN discovery."""

from __future__ import annotations

import socket
from zeroconf import ServiceInfo
from zeroconf.asyncio import AsyncZeroconf


class MdnsAdvertiser:
    def __init__(self, device_id: str, device_name: str, port: int) -> None:
        self.device_id = device_id
        self.device_name = device_name
        self.port = port
        self._aiozc: AsyncZeroconf | None = None
        self._info: ServiceInfo | None = None

    async def start(self) -> None:
        hostname = socket.gethostname()
        ip_addr = self._resolve_local_ip()
        self._info = ServiceInfo(
            type_="_morph._tcp.local.",
            name=f"{self.device_name}._morph._tcp.local.",
            addresses=[socket.inet_aton(ip_addr)],
            port=self.port,
            properties={
                "device_id": self.device_id,
                "os": "linux",
                "version": "1",
            },
            server=f"{hostname}.local.",
        )
        self._aiozc = AsyncZeroconf()
        await self._aiozc.async_register_service(self._info)

    async def stop(self) -> None:
        if self._aiozc is not None and self._info is not None:
            await self._aiozc.async_unregister_service(self._info)
            await self._aiozc.async_close()
        self._aiozc = None
        self._info = None

    @staticmethod
    def _resolve_local_ip() -> str:
        try:
            with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
                sock.connect(("10.255.255.255", 1))
                return str(sock.getsockname()[0])
        except OSError:
            return "127.0.0.1"

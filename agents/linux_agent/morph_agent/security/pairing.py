"""Pairing, token authentication, and replay-protection for Morph."""

from __future__ import annotations

import hmac
import secrets
import time
from dataclasses import dataclass, field


@dataclass
class TrustedDevice:
    device_id: str
    device_name: str
    token: str
    paired_at: float = field(default_factory=time.time)


class PairingManager:
    """Manages pairing PINs, trusted device tokens, and nonce replay prevention."""

    def __init__(self, pairing_pin: str | None = None, max_clock_skew_ms: int = 300_000) -> None:
        self.pairing_pin: str = pairing_pin or f"{secrets.randbelow(1_000_000):06d}"
        self.max_clock_skew_ms = max_clock_skew_ms
        self._trusted: dict[str, TrustedDevice] = {}
        self._seen_nonces: dict[str, float] = {}

    def verify_and_pair(self, device_id: str, device_name: str, pin: str) -> TrustedDevice | None:
        if not hmac.compare_digest(pin.strip(), self.pairing_pin):
            return None
        token = secrets.token_urlsafe(32)
        record = TrustedDevice(device_id=device_id, device_name=device_name, token=token)
        self._trusted[device_id] = record
        return record

    def is_trusted(self, device_id: str, token: str) -> bool:
        record = self._trusted.get(device_id)
        if record is None:
            return False
        return hmac.compare_digest(record.token, token)

    def revoke(self, device_id: str) -> bool:
        return self._trusted.pop(device_id, None) is not None

    def check_replay(self, device_id: str, nonce: str, timestamp_ms: int) -> bool:
        """Returns True if message is fresh and not replayed."""
        now_ms = int(time.time() * 1000)
        if abs(now_ms - timestamp_ms) > self.max_clock_skew_ms:
            return False

        key = f"{device_id}:{nonce}"
        if key in self._seen_nonces:
            return False

        self._seen_nonces[key] = time.time()
        if len(self._seen_nonces) > 2048:
            cutoff = time.time() - (self.max_clock_skew_ms / 1000)
            self._seen_nonces = {k: v for k, v in self._seen_nonces.items() if v >= cutoff}
        return True


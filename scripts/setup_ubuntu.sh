#!/usr/bin/env bash
set -euo pipefail

echo "=== Morph Ubuntu Environment Check ==="

check_cmd() {
  if command -v "$1" >/dev/null 2>&1; then
    echo "[OK] $1 -> $(command -v "$1")"
  else
    echo "[MISSING] $1"
  fi
}

check_cmd python3
check_cmd uv
check_cmd java
check_cmd git
check_cmd bluetoothctl
check_cmd gsettings
check_cmd flutter
check_cmd dart
check_cmd adb
check_cmd clang++
check_cmd cmake
check_cmd ninja

echo ""
echo "To install Linux desktop Flutter build dependencies on Ubuntu:"
echo "  sudo apt-get update && sudo apt-get install -y clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev"
echo ""
echo "To install Flutter SDK:"
echo "  https://docs.flutter.dev/get-started/install/linux"


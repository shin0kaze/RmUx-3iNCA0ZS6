#!/bin/bash
# Обёртка запуска dev.nim (Linux/macOS). Пример: scripts/dev.sh build
cd "$(dirname "$0")/.."
NIM="$(command -v nim || echo "$HOME/.nimble/bin/nim")"
exec "$NIM" r scripts/dev.nim "$@"

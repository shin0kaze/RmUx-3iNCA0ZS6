#!/bin/bash
# Обёртка запуска dev.nims (Linux/macOS). Пример: scripts/dev.sh build
cd "$(dirname "$0")/.."
NIM="$(command -v nim || echo "$HOME/.nimble/bin/nim")"
exec "$NIM" e --hints:off scripts/dev.nims "$@"

#!/bin/bash
# Build THIS plugin's single-protocol registry binary into bin/.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; cd "$HERE/.."
mkdir -p bin
CGO_ENABLED=0 go build -o bin/npm-registry ./cmd/registry
echo "built bin/npm-registry"

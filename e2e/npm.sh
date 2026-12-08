#!/bin/bash
# Real npm CLI e2e against THIS plugin's single-protocol registry binary.
#   hosted:      npm publish a package, then npm install it back, assert the code.
#   pullthrough: npm install an upstream package via the registry, assert the CAS
#                grew (the bytes were cached) and the package works.
# Needs: node/npm, and network for the pull-through (set HTTPS_PROXY).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BIN="${REGISTRY_BIN:-$HERE/../bin/npm-registry}"
BASE="${BASE:-http://127.0.0.1:18080}"
DATA="$(mktemp -d)"
W="$(mktemp -d)"
trap 'kill ${REG:-0} 2>/dev/null; rm -rf "$DATA" "$W"' EXIT

"$BIN" -listen "${BASE#http://}" -data "$DATA" -self-base "$BASE" \
  -upstream-proxy "${HTTPS_PROXY:-}" >/tmp/npm-e2e-reg.log 2>&1 &
REG=$!
for i in $(seq 1 30); do curl -sf "$BASE/healthz" >/dev/null 2>&1 && break; sleep 0.5; done

echo "== hosted publish/install =="
mkdir "$W/pub"; cd "$W/pub"
printf '{"name":"@e2e/hello","version":"1.0.0","main":"i.js"}' > package.json
echo 'module.exports=42;' > i.js
npm publish --registry "$BASE/artifacts/npm/" --//"${BASE#http://}"/artifacts/npm/:_authToken=dummy 2>&1 | tail -2
mkdir "$W/use"; cd "$W/use"; npm init -y >/dev/null 2>&1
npm install @e2e/hello --cache "$W/npmcache" --registry "$BASE/artifacts/npm/" 2>&1 | tail -2
[ "$(node -e 'process.stdout.write(String(require("@e2e/hello")))')" = "42" ] && echo "hosted OK" || { echo "hosted FAIL"; exit 1; }

echo "== pull-through cache =="
before=$(find "$DATA/blobs" -type f 2>/dev/null | wc -l)
npm install left-pad --cache "$W/npmcache" --registry "$BASE/artifacts/npm/" 2>&1 | tail -2
after=$(find "$DATA/blobs" -type f 2>/dev/null | wc -l)
[ "$after" -gt "$before" ] && echo "pull-through OK (cas $before->$after)" || { echo "pull-through FAIL (cas $before->$after)"; exit 1; }
node -e 'if(require("left-pad")("x",3,"-")!=="--x")process.exit(1)' && echo "left-pad OK"

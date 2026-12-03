#!/usr/bin/env bash
# Janus (gluvok, migration branch): create an automatic entry from a device.
# POST /api/entries/automatic with a JSON body (not multipart).
#   x-api-key        the center's raw key: 64 lowercase hex chars (Janus stores its SHA-256)
#   Idempotency-Key  must be a UUIDv7; resending the same key returns 200 "Entry already recorded."
#   body             vehicle_number (optional, null = no plate), weight (> 0), images (URL/path strings)
# Needs BASE_URL and DEVICE_KEY in the environment (or a .env next to this script).
#   ./janus-create-entry.sh [vehicle_number] [weight]
set -euo pipefail

cd "$(dirname "$0")"
[[ -f .env ]] && set -a && source .env && set +a
: "${BASE_URL:?set BASE_URL, e.g. http://localhost:3000}"
: "${DEVICE_KEY:?set DEVICE_KEY to the center API key}"

VEHICLE_NUMBER="${1:-MH12AB1234}"
WEIGHT="${2:-14250.5}"
IDEMPOTENCY_KEY="${IDEMPOTENCY_KEY:-$(python3 -c 'import os,time
b=bytearray(os.urandom(16)); b[0:6]=int(time.time()*1000).to_bytes(6,"big")
b[6]=b[6]&15|0x70; b[8]=b[8]&63|0x80; h=b.hex()
print(f"{h[:8]}-{h[8:12]}-{h[12:16]}-{h[16:20]}-{h[20:]}")')}"

echo "Idempotency-Key: $IDEMPOTENCY_KEY" >&2

curl -sS -X POST "$BASE_URL/api/entries/automatic" \
  -H "Content-Type: application/json" \
  -H "x-api-key: $DEVICE_KEY" \
  -H "Idempotency-Key: $IDEMPOTENCY_KEY" \
  -d "{
    \"vehicle_number\": \"$VEHICLE_NUMBER\",
    \"weight\": $WEIGHT,
    \"images\": [\"entries/1.jpg\", \"entries/2.jpg\"]
  }"
echo

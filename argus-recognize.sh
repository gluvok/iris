#!/usr/bin/env bash
# Argus ANPR: plate detection. POST /recognize, multipart with one field `file`
# (JPEG, PNG, WebP or BMP). Argus binds to loopback, so call it from the same host.
#   ./argus-recognize.sh [image]      (default: fixtures/1.jpg)
set -euo pipefail

ARGUS_URL="${ARGUS_URL:-http://127.0.0.1:8000}"
IMAGE="${1:-fixtures/1.jpg}"

curl -sS -X POST "$ARGUS_URL/recognize" \
  -H "Accept: application/json" \
  -F "file=@${IMAGE};type=image/jpeg"
echo

#!/usr/bin/env bash
#   Copyright 2026 Neaera Consulting LLC
#
#   Licensed under the Apache License, Version 2.0 (the "License");
#   you may not use this file except in compliance with the License.
#   You may obtain a copy of the License at
#
#       http://www.apache.org/licenses/LICENSE-2.0
#
#   Unless required by applicable law or agreed to in writing, software
#   distributed under the License is distributed on an "AS IS" BASIS,
#   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#   See the License for the specific language governing permissions and
#   limitations under the License.

# Smoke test the API container started with docker-compose-api.yml: checks that it doesn't run
# as root, and that the API converts messages through the native library in the image.
# Requires curl and jq.  Run it from anywhere in the repository:
#
#   docker compose -f docker-compose-api.yml up --build -d
#   bash scripts/test-api-image.sh
#   docker compose -f docker-compose-api.yml down

set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

base=${BASE_URL:-http://localhost:4000}
resources=j2735-2024-ffm-lib/src/test/resources/j2735ffm
failures=0

# check DESCRIPTION RESPONSE COMMAND...
# Pipes RESPONSE to COMMAND and reports OK or FAIL, showing the start of RESPONSE on failure
check() {
  local description=$1 response=$2
  shift 2
  if "$@" <<< "$response" > /dev/null 2>&1; then
    echo "OK    $description"
  else
    echo "FAIL  $description"
    echo "      ${response:0:500}"
    failures=$((failures + 1))
  fi
}

# post PATH CONTENT_TYPE DATA
# Prints the response body.  DATA can be @file to send a file
post() {
  curl -sS --fail-with-body -H "Content-Type: $2" --data-binary "$3" "$base$1"
}

# Wait up to about 2 minutes for the API to start
if ! curl -s --fail --retry 60 --retry-delay 2 --retry-all-errors -o /dev/null "$base/health"; then
  echo "FAIL  the API didn't answer GET /health"
  exit 1
fi
echo "OK    GET /health"

uid=$(docker compose -f docker-compose-api.yml exec -T api id -u < /dev/null)
check "the container runs as a non-root user (uid $uid)" "$uid" grep -qE '^[1-9][0-9]*$'

bsm_hex=$(tr -d '[:space:]' < "$resources/BSM_MF.hex")

xer=$(post /uper/hex/xer text/plain "$bsm_hex")
check "UPER hex -> XER decodes a BSM MessageFrame" "$xer" grep -q '<messageId>20</messageId>'

uper_hex=$(post /xer/uper/hex application/xml "$xer")
check "XER -> UPER hex re-encodes the BSM to the original bytes" "$uper_hex" grep -qixF "$bsm_hex"

jer=$(post /uper/hex/jer text/plain "$bsm_hex")
check "UPER hex -> JER decodes a BSM MessageFrame" "$jer" jq -e '.messageId == 20'

dot2_jer=$(post /oer/hex/jer text/plain "@$resources/Ieee1609Dot2Data_unsecured_bsm.coer.hex")
check "OER hex -> JER decodes IEEE 1609.2 Data" "$dot2_jer" jq -e '.protocolVersion == 3'

# Each input line gives one output line, empty if it fails to convert
messages=j2735-2024-api/http-tests/messages_uper.txt
count=$(grep -c . "$messages")
batch=$(post /batch/uper/jer/MessageFrame text/plain "@$messages")
# shellcheck disable=SC2016  # $count is a jq variable
check "batch UPER hex -> JER decodes all $count messages" "$batch" \
  jq -se --argjson count "$count" 'length == $count and all(has("messageId"))'

status=$(curl -sS -o /dev/null -w '%{http_code}' -H 'Content-Type: text/plain' --data-binary '00' \
  "$base/batch/foo/jer/MessageFrame")
check "batch with an unsupported encoding returns 400" "$status" grep -qx 400

docs=$(curl -sS --fail-with-body "$base/api-docs")
check "GET /api-docs returns the OpenAPI document" "$docs" jq -e 'has("openapi")'

if ((failures > 0)); then
  echo
  echo "$failures check(s) failed."
  exit 1
fi
echo
echo "The API image works."

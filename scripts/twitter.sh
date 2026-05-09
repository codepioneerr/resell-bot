#!/usr/bin/env bash
# GetXAPI wrapper. All Twitter/X searches go through here.
# Usage: bash scripts/twitter.sh <search|search-user|trending> [args]

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$ROOT/.env"
if [[ -f "$ENV_FILE" ]]; then set -a; source "$ENV_FILE"; set +a; fi

if [[ -z "${GETXAPI_KEY:-}" ]]; then
  echo "GETXAPI_KEY not set in environment" >&2
  exit 3
fi

BASE="https://api.getxapi.com/v1"
cmd="${1:-}"
shift || true

encode() {
  python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$1"
}

case "$cmd" in
  search)
    q="${1:?usage: search '<keywords>'}"
    curl -fsS -H "Authorization: Bearer $GETXAPI_KEY" \
      "$BASE/search/recent?query=$(encode "$q")&max_results=50"
    ;;
  search-user)
    handle="${1:?usage: search-user '@handle'}"
    handle="${handle#@}"
    curl -fsS -H "Authorization: Bearer $GETXAPI_KEY" \
      "$BASE/users/by/username/$handle/tweets?max_results=20"
    ;;
  trending)
    curl -fsS -H "Authorization: Bearer $GETXAPI_KEY" \
      "$BASE/trends/streetwear"
    ;;
  *)
    echo "Usage: twitter.sh <search|search-user|trending> [args]" >&2
    exit 1
    ;;
esac
echo

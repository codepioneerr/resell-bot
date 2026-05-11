#!/usr/bin/env bash
# Telegram Bot API wrapper. All notifications go through here.
# Usage: bash scripts/telegram.sh alert '<item>' '<margin>' '<tier>' '<url>'
#        bash scripts/telegram.sh message '<text>'

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$ROOT/.env"
FALLBACK="$ROOT/NOTIFICATIONS.md"
if [[ -f "$ENV_FILE" ]]; then set -a; source "$ENV_FILE"; set +a; fi

TOKEN="${TELEGRAM_BOT_TOKEN:-}"
CHAT="${TELEGRAM_CHAT_ID:-}"
cmd="${1:-}"
shift || true

# Graceful fallback if credentials missing
if [[ -z "$TOKEN" || -z "$CHAT" ]]; then
  printf '\n## %s (fallback — Telegram not configured)\n%s\n' \
    "$(date '+%Y-%m-%d %H:%M')" "$*" >> "$FALLBACK"
  echo '[telegram fallback] appended to NOTIFICATIONS.md'
  exit 0
fi

send() {
  local payload
  payload=$(python3 -c "import json,sys; print(json.dumps({'chat_id':sys.argv[1],'text':sys.argv[2],'parse_mode':'HTML','disable_web_page_preview':True}))" "$CHAT" "$1")
  curl -fsS -X POST \
    "https://api.telegram.org/bot$TOKEN/sendMessage" \
    -H 'Content-Type: application/json' \
    -d "$payload"
}

case "$cmd" in
  alert)
    item="$1"; margin="$2"; tier="$3"; url="$4"
    case "$tier" in
      S)    prefix="🔥🔥🔥 <b>S-TIER FIRE DEAL</b>" ;;
      A)    prefix="✅ <b>A-TIER STRONG DEAL</b>" ;;
      B)    prefix="🟡 <b>B-TIER WATCH</b>" ;;
      CHEAP) prefix="💰 <b>CHEAP FLIP</b>" ;;
      *)    prefix="📦 Deal" ;;
    esac
    msg="$prefix
<b>$item</b>
Margin: <b>${margin}%</b>
Source: $url"
    send "$msg"
    ;;
  message)
    send "$*"
    ;;
  *)
    echo "Usage: telegram.sh <alert|message> [args]" >&2
    exit 1
    ;;
esac
echo

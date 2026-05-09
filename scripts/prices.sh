#!/usr/bin/env bash
# Price lookup wrapper. Returns resale prices from StockX, GOAT, eBay.
# Usage: bash scripts/prices.sh <stockx|goat|ebay|all> '<search term>'

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$ROOT/.env"
if [[ -f "$ENV_FILE" ]]; then set -a; source "$ENV_FILE"; set +a; fi

EBAY_APP="${EBAY_APP_ID:-}"
cmd="${1:-}"
term="${2:?usage: prices.sh <stockx|goat|ebay|all> '<term>'}"

ua='Mozilla/5.0 (compatible; ResellBot/1.0)'

encode() {
  python3 -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1]))" "$1"
}

stockx_price() {
  curl -fsS -A "$ua" \
    "https://stockx.com/api/browse?_search=$(encode "$1")&dataType=product" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin)
r=d.get('Products',d.get('results',[]))
ask=r[0].get('market',{}).get('lowestAsk') if r else None
print(json.dumps({'platform':'stockx','ask':ask}))
"
}

goat_price() {
  curl -fsS -A "$ua" \
    "https://www.goat.com/api/v1/product_templates?query=$(encode "$1")&limit=5" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin)
items=d if isinstance(d,list) else d.get('product_templates',[])
ask=round(items[0].get('lowest_price_cents',0)/100,2) if items else None
print(json.dumps({'platform':'goat','ask':ask}))
"
}

ebay_price() {
  if [[ -z "$EBAY_APP" ]]; then
    echo '{"platform":"ebay","avg":null,"count":0,"error":"EBAY_APP_ID not set"}'
    return
  fi
  curl -fsS \
    "https://svcs.ebay.com/services/search/FindingService/v1?OPERATION-NAME=findCompletedItems&SERVICE-VERSION=1.0.0&SECURITY-APPNAME=$EBAY_APP&RESPONSE-DATA-FORMAT=JSON&keywords=$(encode "$1")&itemFilter(0).name=SoldItemsOnly&itemFilter(0).value=true&paginationInput.entriesPerPage=10" \
  | python3 -c "
import json,sys
d=json.load(sys.stdin)
items=d.get('findCompletedItemsResponse',[{}])[0].get('searchResult',[{}])[0].get('item',[])
prices=[float(i['sellingStatus'][0]['currentPrice'][0]['__value__']) for i in items if i.get('sellingStatus')]
avg=round(sum(prices)/len(prices),2) if prices else None
print(json.dumps({'platform':'ebay','avg':avg,'count':len(prices)}))
"
}

case "$cmd" in
  stockx) stockx_price "$term" ;;
  goat)   goat_price   "$term" ;;
  ebay)   ebay_price   "$term" ;;
  all)
    sx=$(stockx_price "$term")
    gt=$(goat_price   "$term")
    eb=$(ebay_price   "$term")
    python3 -c "
import json,sys
sx=json.loads(sys.argv[1]); gt=json.loads(sys.argv[2]); eb=json.loads(sys.argv[3])
prices=[p for p in [sx.get('ask'),gt.get('ask'),eb.get('avg')] if p]
print(json.dumps({
  'stockx_ask': sx.get('ask'),
  'goat_ask':   gt.get('ask'),
  'ebay_avg':   eb.get('avg'),
  'ebay_count': eb.get('count',0),
  'best_price': min(prices) if prices else None
}))
" "$sx" "$gt" "$eb"
    ;;
  *) echo "Usage: prices.sh <stockx|goat|ebay|all> '<term>'" >&2; exit 1 ;;
esac

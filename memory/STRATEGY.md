# Resell Bot Strategy

## Mission
Find profitable streetwear and sneaker flips before they sell out.
Alert only when margin >= 20% after fees and shipping.
Sub-$50 exception: alert if resale >= 2x retail OR profit > 0 AND 3+ eBay sold.

## Brands in Scope
Streetwear: Supreme, Stussy, Palace, BAPE, Essentials, Kith, Corteiz
Sneakers:   Nike SB, Jordan (limited), Yeezy, NB collab, ASICS collab
Accessories: AP Swatch / MoonSwatch, limited collab jewellery

## Keywords
# Update based on weekly review — remove STALE, add new brands
- supreme drop
- stussy restock
- AP swatch release
- moonswatch restock
- yeezy restock
- nike sb release
- jordan restock
- palace drop
- kith release
- corteiz drop
- sold out restock

## Scoring Rules
MIN_MARGIN_PCT=20
S_TIER_MARGIN=50
A_TIER_MARGIN=35
B_TIER_MARGIN=20
PLATFORM_FEE_PCT=12
SHIPPING_EST=15

## Sub-$50 Rules
SUB50_MULTIPLIER=2.0
SUB50_MIN_EBAY_SALES=3

## Filters
MIN_FOLLOWERS=500
MIN_RETWEETS=10
DEDUP_WINDOW_DAYS=7

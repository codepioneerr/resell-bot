---
description: Look up current resale prices for any item across all platforms
---

Price lookup only. No alerts, no file writes, no commits.
Prompt for item name if not provided.

1. bash scripts/prices.sh all '<item>'
2. Print table: StockX ask | GOAT ask | eBay avg (N sold) | Best price
3. Compute and print margin at 20%, 35%, and 50% thresholds.
4. Apply sub-$50 2x check and report whether it would trigger a Cheap Flip alert.

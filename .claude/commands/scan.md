---
description: Run a manual deal scan for a specific item or keyword
---

Manual deal scan. Prompt for search term if not provided.

1. Read memory/STRATEGY.md for margin threshold and brands in scope.
2. bash scripts/twitter.sh search '<term>'
3. For each relevant tweet: bash scripts/prices.sh all '<item>'
4. Print margin calculation table for each result.
5. Apply sub-$50 rule where relevant.
6. If margin >= threshold (or sub-$50 rule passes), ask 'fire Telegram alert? (y/n)'
7. On confirm: bash scripts/telegram.sh alert '<item>' '<margin>' '<tier>' '<url>'
8. Append result to memory/DEALS-LOG.md. No auto-commit in local mode.

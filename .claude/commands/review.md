---
description: Generate an on-demand review of deals found so far
---

Manual review. Reads current memory state and prints a summary inline.

1. Read all memory files.
2. Compute the same metrics as the weekly-review routine.
3. Print the full review in chat.
4. Ask 'write to WEEKLY-REVIEW.md and send Telegram summary? (y/n)'
5. On confirm: append to file and fire Telegram message.

# Resell Bot

Autonomous reselling intelligence bot. Monitors Twitter/X for streetwear and sneaker drops, cross-references resale prices on StockX, GOAT, and eBay, scores deals by margin, and fires tiered Telegram alerts when a flip clears 20% profit.

## What It Does

- **Deal scanner** — searches Twitter every 30 min (9am–10pm weekdays) for drop keywords, looks up resale prices, and alerts on profitable flips
- **Price tracker** — checks watchlist items at 9am and 6pm daily, flags significant price moves
- **Weekly review** — Sunday 6pm summary: metrics, keyword performance, grade

## Quickstart

### 1. Get Your API Keys

| Service | Where to sign up | Cost |
|---------|-----------------|------|
| GetXAPI (Twitter/X data) | getxapi.com | $0.10 free credits; $0.001/call after |
| Telegram Bot Token | Message @BotFather → /newbot | Free |
| Telegram Chat ID | Message your bot, then visit `https://api.telegram.org/bot<TOKEN>/getUpdates` | Free |
| eBay App ID | developer.ebay.com → My Keys | Free (read-only) |

### 2. Configure Your Environment

```bash
cp env.template .env
# Open .env and fill in all four keys
```

### 3. Test Telegram

```bash
source .env
bash scripts/telegram.sh message "ResellBot is online 🔥"
```

You should get the message on your phone within a second.

### 4. Test a Price Lookup

```bash
source .env
bash scripts/prices.sh all "supreme box logo hoodie"
```

### 5. Run a Manual Deal Scan

Open Claude Code in this folder and run:

```
/scan
```

Claude will prompt for a keyword, search Twitter, look up prices, and show you the margin table before asking whether to fire a Telegram alert.

### 6. Set Up Cloud Routines

Push this repo to GitHub, then create three Claude Code cloud routines — one per file in `routines/`. Paste each prompt verbatim. Use these cron schedules:

| Routine | File | Cron |
|---------|------|------|
| Deal scanner | routines/deal-scanner.md | `*/30 9-22 * * 1-5` |
| Price tracker | routines/price-tracker.md | `0 9,18 * * 1-5` |
| Weekly review | routines/weekly-review.md | `0 18 * * 0` |

### 7. Add Items to Your Watchlist

Edit `memory/WATCHLIST.md` and add rows to the table. The price tracker picks them up on the next run.

## Slash Commands

| Command | What it does |
|---------|-------------|
| `/scan` | Manual deal scan — searches Twitter, shows margin table, asks before alerting |
| `/prices` | Price lookup only — no writes, no alerts |
| `/review` | On-demand weekly review — prints inline, asks before writing to file |

## Alert Tiers

| Tier | Trigger | Telegram format |
|------|---------|----------------|
| S 🔥🔥🔥 | 50%+ margin | FIRE DEAL — bold + emojis |
| A ✅ | 35–49% margin | STRONG DEAL |
| B 🟡 | 20–34% margin | WATCH — compact |
| CHEAP 💰 | Sub-$50: 2x retail OR profit > 0 + 3 eBay sales | CHEAP FLIP |

Items below 20% margin are logged as SKIPPED — no alert sent.

## Project Layout

```
├── CLAUDE.md                  Agent instructions (read every session)
├── env.template               Copy to .env and fill in your keys
├── .gitignore
├── scripts/
│   ├── twitter.sh             GetXAPI wrapper
│   ├── prices.sh              StockX / GOAT / eBay price lookup
│   └── telegram.sh            Notification sender
├── routines/
│   ├── deal-scanner.md        Cloud routine: drop scanner
│   ├── price-tracker.md       Cloud routine: price watcher
│   └── weekly-review.md       Cloud routine: Sunday review
├── .claude/commands/
│   ├── scan.md                /scan slash command
│   ├── prices.md              /prices slash command
│   └── review.md              /review slash command
└── memory/
    ├── STRATEGY.md            Keywords, rules, thresholds
    ├── WATCHLIST.md           Items to price-track daily
    ├── DEALS-LOG.md           All deals found (dedup source)
    ├── PRICE-HISTORY.md       Historical prices per item
    └── WEEKLY-REVIEW.md       Sunday review archive
```

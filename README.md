# SQL Stock Portfolio Tracker

A personal investment portfolio tracker built with SQLite, using real trading data exported from Trading 212.

## Overview

I built this project to practise SQL on data I actually care about. It takes 2,020 real transactions across 348 stocks (August 2025 to May 2026), loads them into a structured SQLite database, and answers questions about my portfolio using SQL including JOINs, CTEs, and window functions.

**Total deposited:** £5,690 across 47 deposits  
**Open positions:** 150 stocks  
**Closed trades:** 434 sell transactions  
**Dividend payments:** 146

---

## Project Structure

```
portfolio-tracker/
├── data/
│   └── trading212_export.csv     # Raw Trading 212 export (2,020 transactions)
├── scripts/
│   ├── import_csv.py             # Parses CSV and loads data into SQLite
│   └── fetch_prices.py           # Fetches live prices via yfinance
├── sql/
│   ├── 01_create_tables.sql      # Schema: stocks, transactions, prices
│   ├── 02_holdings.sql           # Current share count per open position
│   ├── 03_cost_basis.sql         # Average buy price per stock (CTE)
│   ├── 04_portfolio_value.sql    # Current value and unrealised P&L
│   ├── 05_performance_ranking.sql # Best/worst performers (window function)
│   ├── 06_realised_pl.sql        # Profit locked in from closed trades
│   ├── 07_dividends.sql          # Dividend income per stock
│   ├── 08_deposits_over_time.sql # Running deposit total (window function)
│   └── 09_portfolio_summary.sql  # Full portfolio snapshot
└── portfolio.db                  # SQLite database (generated locally, not tracked)
```

---

## Setup

**Requirements:** Python 3, SQLite, [SQLTools](https://marketplace.visualstudio.com/items?itemName=mtxr.sqltools) and the SQLite driver extension for VS Code.

**Install Python dependency:**
```bash
pip3 install yfinance
```

**Step 1 - Create the database tables:**
Open `sql/01_create_tables.sql` in VS Code and run it via SQLTools.

**Step 2 - Add your Trading 212 export:**
Export your transaction history from Trading 212 and place the CSV file at `data/trading212_export.csv`. The file is excluded from this repo to keep personal account data private.

**Step 3 - Import your transactions:**
```bash
python3 scripts/import_csv.py
```

**Step 4 - Fetch live prices:**
```bash
python3 scripts/fetch_prices.py
```
This pulls current prices from Yahoo Finance and converts everything to GBP automatically. It covers around 146 out of 150 positions, since a small number of stocks are not listed on Yahoo Finance.

**Step 5 - Run any query** in the `sql/` folder via SQLTools.

---

## SQL Concepts Demonstrated

### JOINs
Every portfolio query joins `transactions` to `stocks` (for the ticker and name) and to `prices` (for the current value). For example, `04_portfolio_value.sql` uses three JOINs to pull all three tables together into one result.

### CTEs (Common Table Expressions)
Complex calculations are broken into named steps using `WITH`. In `03_cost_basis.sql` for example, one CTE calculates total buy spend, another calculates current holdings, and then the final query joins them. This makes each step easy to read and test on its own.

### Window Functions
`08_deposits_over_time.sql` uses `SUM() OVER (ORDER BY timestamp)` to build a running deposit total without collapsing the rows. `05_performance_ranking.sql` uses `RANK() OVER (ORDER BY return_pct DESC)` to automatically rank every position by performance.

---

## Database Schema

```sql
stocks        -- one row per unique stock (ISIN, ticker, name)
transactions  -- every row from the CSV (buys, sells, dividends, deposits)
prices        -- current price per stock in GBP, updated by fetch_prices.py
```

`isin` is used as the primary key for `stocks` rather than ticker, because ISINs are globally unique. Tickers are not - two different stocks on different exchanges can share the same ticker symbol.

---

## Key Queries

| File | Question answered |
|---|---|
| `02_holdings.sql` | How many shares do I hold in each stock? |
| `04_portfolio_value.sql` | What is each position worth today? |
| `05_performance_ranking.sql` | Which stocks are my best and worst performers? |
| `06_realised_pl.sql` | How much profit have I locked in from closed trades? |
| `07_dividends.sql` | How much dividend income have I earned? |
| `08_deposits_over_time.sql` | How has my total investment grown over time? |
| `09_portfolio_summary.sql` | What is my overall portfolio return? |

---

## Notes

- All values are stored and calculated in GBP
- USD-priced stocks are converted using the live GBP/USD rate at the time `fetch_prices.py` is run
- UK stocks priced in pence (GBX) are automatically corrected to GBP using a sanity check against the average buy price from transaction history
- Unrealised P&L uses the average cost method: average buy price multiplied by shares still held
- Realised P&L is taken directly from the result Trading 212 reports on each sell transaction
- `portfolio.db` and the CSV export are both excluded from version control

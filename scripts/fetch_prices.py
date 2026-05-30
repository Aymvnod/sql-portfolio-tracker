import sqlite3
import os
from datetime import datetime

try:
    import yfinance as yf
except ImportError:
    print("Run: pip3 install yfinance")
    exit(1)

DB_PATH = os.path.join(os.path.dirname(__file__), '..', 'portfolio.db')

conn = sqlite3.connect(DB_PATH)
cur = conn.cursor()

cur.execute("""
    WITH holdings AS (
        SELECT isin,
               SUM(CASE
                   WHEN action IN ('Market buy','Limit buy','Stop buy','Stock split open') THEN shares
                   WHEN action IN ('Market sell','Limit sell','Stop sell','Stock split close') THEN -shares
                   ELSE 0 END) AS shares_held
        FROM transactions
        GROUP BY isin
        HAVING shares_held > 0.0001
    ),
    buy_avg AS (
        SELECT isin,
               SUM(total_gbp) / NULLIF(SUM(shares), 0) AS avg_cost_gbp,
               MAX(price_currency) AS price_currency
        FROM transactions
        WHERE action IN ('Market buy','Limit buy','Stop buy')
        GROUP BY isin
    )
    SELECT s.isin, s.ticker, ba.avg_cost_gbp, ba.price_currency
    FROM holdings h
    JOIN stocks s  ON h.isin = s.isin
    JOIN buy_avg ba ON h.isin = ba.isin
""")

stocks = cur.fetchall()
print(f"Fetching prices for {len(stocks)} stocks...")

try:
    gbpusd_rate = yf.Ticker("GBPUSD=X").fast_info['lastPrice']
    print(f"Live GBP/USD rate: {gbpusd_rate:.4f}")
except Exception:
    gbpusd_rate = 1.27
    print("Using fallback GBP/USD: 1.27")

now = datetime.utcnow().strftime('%Y-%m-%d %H:%M:%S')
success = 0
failed = []

for isin, ticker, avg_cost_gbp, price_currency in stocks:
    candidates = [ticker] if price_currency == 'USD' else [ticker + ".L", ticker]
    price_gbp = None

    for try_ticker in candidates:
        try:
            fi = yf.Ticker(try_ticker).fast_info
            raw_price = fi['lastPrice']
            yf_currency = str(fi.get('currency', '')).upper()

            if not raw_price or raw_price <= 0:
                continue

            if yf_currency == 'USD':
                price_gbp = raw_price / gbpusd_rate
            elif yf_currency == 'GBX':
                price_gbp = raw_price / 100
            else:
                price_gbp = raw_price

            # If fetched price is 50x what we actually paid, it's still in pence
            if avg_cost_gbp and avg_cost_gbp > 0 and (price_gbp / avg_cost_gbp) > 50:
                price_gbp = price_gbp / 100
                print(f"  FIX {ticker:<10} pence corrected → £{price_gbp:.4f}")

            break
        except Exception:
            continue

    if price_gbp and price_gbp > 0:
        cur.execute(
            "INSERT OR REPLACE INTO prices (isin, price_gbp, updated_at) VALUES (?, ?, ?)",
            (isin, round(price_gbp, 6), now)
        )
        success += 1
        print(f"  OK  {ticker:<10} £{price_gbp:.4f}")
    else:
        failed.append(ticker)
        print(f"  --  {ticker:<10} not found")

conn.commit()
conn.close()
print(f"\nDone: {success}/{len(stocks)} prices fetched.")
if failed:
    print(f"Missing ({len(failed)}): {', '.join(failed)}")
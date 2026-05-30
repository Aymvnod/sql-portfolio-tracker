import csv
import sqlite3
import os

DB_PATH  = os.path.join(os.path.dirname(__file__), '..', 'portfolio.db')
CSV_PATH = os.path.join(os.path.dirname(__file__), '..', 'data', 'trading212_export.csv')

def clean(value):
    v = value.strip()
    return None if v == '' else v

def to_float(value):
    v = clean(value)
    return float(v) if v is not None else None

conn = sqlite3.connect(DB_PATH)
conn.execute("PRAGMA foreign_keys = ON")
cur = conn.cursor()

stocks_seen = set()
stock_count = 0
tx_count = 0

with open(CSV_PATH, newline='', encoding='utf-8-sig') as f:
    reader = csv.DictReader(f)
    for row in reader:
        isin   = clean(row['ISIN'])
        ticker = clean(row['Ticker'])
        name   = clean(row['Name'])

        if isin and isin not in stocks_seen:
            cur.execute(
                "INSERT OR IGNORE INTO stocks (isin, ticker, name) VALUES (?, ?, ?)",
                (isin, ticker, name)
            )
            stocks_seen.add(isin)
            stock_count += 1

        cur.execute("""
            INSERT OR IGNORE INTO transactions (
                transaction_ref, action, timestamp, isin,
                shares, price_per_share, price_currency, exchange_rate,
                total_gbp, result_gbp,
                withholding_tax, stamp_duty, currency_conversion_fee,
                notes, record_date
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, (
            clean(row['ID']),
            clean(row['Action']),
            clean(row['Time']),
            isin,
            to_float(row['No. of shares']),
            to_float(row['Price / share']),
            clean(row['Currency (Price / share)']),
            to_float(row['Exchange rate']),
            to_float(row['Total']),
            to_float(row['Result']),
            to_float(row['Withholding tax']),
            to_float(row['Stamp duty reserve tax']),
            to_float(row['Currency conversion fee']),
            clean(row['Notes']),
            clean(row['Record Date'])
        ))
        tx_count += 1

conn.commit()
conn.close()
print(f"Done. {stock_count} stocks, {tx_count} transactions imported.")
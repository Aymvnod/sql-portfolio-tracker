CREATE TABLE stocks (
    isin        TEXT PRIMARY KEY,
    ticker      TEXT NOT NULL,
    name        TEXT NOT NULL
);

CREATE TABLE transactions (
    id                      INTEGER PRIMARY KEY AUTOINCREMENT,
    transaction_ref         TEXT UNIQUE,
    action                  TEXT NOT NULL,
    timestamp               TEXT NOT NULL,
    isin                    TEXT REFERENCES stocks(isin),
    shares                  REAL,
    price_per_share         REAL,
    price_currency          TEXT,
    exchange_rate           REAL,
    total_gbp               REAL,
    result_gbp              REAL,
    withholding_tax         REAL,
    stamp_duty              REAL,
    currency_conversion_fee REAL,
    notes                   TEXT,
    record_date             TEXT
);


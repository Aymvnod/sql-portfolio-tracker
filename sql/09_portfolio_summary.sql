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
buy_stats AS (
    SELECT isin,
           SUM(total_gbp) / SUM(shares) AS avg_buy_price_gbp
    FROM transactions
    WHERE action IN ('Market buy','Limit buy','Stop buy')
    GROUP BY isin
),
unrealised AS (
    SELECT ROUND(SUM((h.shares_held * p.price_gbp) - (bs.avg_buy_price_gbp * h.shares_held)), 2) AS total_unrealised_gbp,
           ROUND(SUM(h.shares_held * p.price_gbp), 2) AS portfolio_value_gbp
    FROM holdings h
    JOIN prices p    ON h.isin = p.isin
    JOIN buy_stats bs ON h.isin = bs.isin
),
realised AS (
    SELECT ROUND(SUM(result_gbp), 2) AS total_realised_gbp
    FROM transactions
    WHERE action LIKE '%sell%' AND result_gbp IS NOT NULL
),
deposits AS (
    SELECT ROUND(SUM(total_gbp), 2) AS total_deposited_gbp
    FROM transactions
    WHERE action = 'Deposit'
),
dividends AS (
    SELECT ROUND(SUM(total_gbp), 2) AS total_dividends_gbp
    FROM transactions
    WHERE action LIKE 'Dividend%'
)
SELECT
    d.total_deposited_gbp,
    u.portfolio_value_gbp,
    r.total_realised_gbp,
    u.total_unrealised_gbp,
    div.total_dividends_gbp,
    ROUND(r.total_realised_gbp + u.total_unrealised_gbp + div.total_dividends_gbp, 2) AS total_return_gbp
FROM deposits d, unrealised u, realised r, dividends div;
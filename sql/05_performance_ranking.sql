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
cost_basis AS (
    SELECT isin, SUM(total_gbp) AS total_spent_gbp
    FROM transactions
    WHERE action IN ('Market buy','Limit buy','Stop buy')
    GROUP BY isin
),
portfolio AS (
    SELECT
        s.ticker,
        s.name,
        h.shares_held,
        p.price_gbp,
        ROUND(h.shares_held * p.price_gbp, 2)                          AS current_value_gbp,
        ROUND(cb.total_spent_gbp, 2)                                    AS total_spent_gbp,
        ROUND((h.shares_held * p.price_gbp) - cb.total_spent_gbp, 2)   AS unrealised_pl_gbp,
        ROUND(((h.shares_held * p.price_gbp) - cb.total_spent_gbp)
              / cb.total_spent_gbp * 100, 2)                            AS return_pct
    FROM holdings h
    JOIN stocks s      ON h.isin = s.isin
    JOIN prices p      ON h.isin = p.isin
    JOIN cost_basis cb ON h.isin = cb.isin
)
SELECT
    ticker,
    name,
    current_value_gbp,
    unrealised_pl_gbp,
    return_pct,
    RANK() OVER (ORDER BY return_pct DESC) AS performance_rank
FROM portfolio
ORDER BY return_pct DESC;
WITH holdings AS (
    SELECT
        t.isin,
        SUM(
            CASE
                WHEN t.action IN ('Market buy', 'Limit buy', 'Stop buy', 'Stock split open') THEN t.shares
                WHEN t.action IN ('Market sell', 'Limit sell', 'Stop sell', 'Stock split close') THEN -t.shares
                ELSE 0
            END
        ) AS shares_held
    FROM transactions t
    GROUP BY t.isin
    HAVING shares_held > 0.0001
),
cost_basis AS (
    SELECT
        isin,
        SUM(total_gbp) AS total_spent_gbp
    FROM transactions
    WHERE action IN ('Market buy', 'Limit buy', 'Stop buy')
    GROUP BY isin
)
SELECT
    s.ticker,
    s.name,
    ROUND(h.shares_held, 4)                                        AS shares_held,
    ROUND(p.price_gbp, 4)                                          AS current_price_gbp,
    ROUND(h.shares_held * p.price_gbp, 2)                         AS current_value_gbp,
    ROUND(cb.total_spent_gbp, 2)                                   AS total_spent_gbp,
    ROUND((h.shares_held * p.price_gbp) - cb.total_spent_gbp, 2)  AS unrealised_pl_gbp,
    ROUND(
        ((h.shares_held * p.price_gbp) - cb.total_spent_gbp)
        / cb.total_spent_gbp * 100
    , 2)                                                           AS return_pct
FROM holdings h
JOIN stocks s       ON h.isin = s.isin
JOIN prices p       ON h.isin = p.isin
JOIN cost_basis cb  ON h.isin = cb.isin
ORDER BY current_value_gbp DESC;
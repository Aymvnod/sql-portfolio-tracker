WITH buy_totals AS (
    SELECT
        t.isin,
        SUM(t.shares)    AS total_shares_bought,
        SUM(t.total_gbp) AS total_spent_gbp
    FROM transactions t
    WHERE t.action IN ('Market buy', 'Limit buy', 'Stop buy')
    GROUP BY t.isin
),
current_holdings AS (
    SELECT
        t.isin,
        SUM(
            CASE
                WHEN t.action IN ('Market buy', 'Limit buy', 'Stop buy', 'Stock split open')
                    THEN t.shares
                WHEN t.action IN ('Market sell', 'Limit sell', 'Stop sell', 'Stock split close')
                    THEN -t.shares
                ELSE 0
            END
        ) AS shares_held
    FROM transactions t
    GROUP BY t.isin
    HAVING shares_held > 0.0001
)
SELECT
    s.ticker,
    s.name,
    ROUND(ch.shares_held, 4)                            AS shares_held,
    ROUND(bt.total_spent_gbp, 2)                        AS total_spent_gbp,
    ROUND(bt.total_spent_gbp / bt.total_shares_bought, 4) AS avg_buy_price_gbp
FROM current_holdings ch
JOIN buy_totals bt ON ch.isin = bt.isin
JOIN stocks s      ON ch.isin = s.isin
ORDER BY total_spent_gbp DESC;
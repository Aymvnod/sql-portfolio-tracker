SELECT COUNT(*) as open_positions
FROM (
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
);
SELECT
    s.ticker,
    s.name,
    COUNT(*)                    AS number_of_sells,
    ROUND(SUM(t.result_gbp), 2) AS total_realised_pl_gbp
FROM transactions t
JOIN stocks s ON t.isin = s.isin
WHERE t.action IN ('Market sell', 'Limit sell', 'Stop sell')
AND t.result_gbp IS NOT NULL
GROUP BY t.isin
ORDER BY total_realised_pl_gbp DESC;
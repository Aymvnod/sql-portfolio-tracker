SELECT
    s.ticker,
    s.name,
    COUNT(*)                    AS dividend_payments,
    ROUND(SUM(t.total_gbp), 2)  AS total_dividends_gbp
FROM transactions t
JOIN stocks s ON t.isin = s.isin
WHERE t.action LIKE 'Dividend%'
GROUP BY t.isin
ORDER BY total_dividends_gbp DESC;
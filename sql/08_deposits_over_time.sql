SELECT
    DATE(timestamp)                                   AS deposit_date,
    total_gbp                                         AS amount_gbp,
    SUM(total_gbp) OVER (ORDER BY timestamp)          AS running_total_gbp
FROM transactions
WHERE action = 'Deposit'
ORDER BY timestamp;
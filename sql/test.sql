SELECT COUNT(*)                        AS NonZeroRows,
       COUNT(DISTINCT TransactionDate) AS Dates,
       COUNT(DISTINCT CustomerID)      AS Customers,
       MIN(TransactionDate)            AS FirstDate,
       MAX(TransactionDate)            AS LastDate,
       SUM(OutstandingBalance)         AS SumOfColumn
FROM gold.vw_CustomerLedger
WHERE OutstandingBalance <> 0;
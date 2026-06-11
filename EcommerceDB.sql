CREATE DATABASE EcommerceDB

SELECT * FROM dbo.Cleaned_Data

SELECT COUNT(*) AS TotalRows
FROM dbo.Cleaned_Data;

SELECT TOP 5 *
FROM dbo.Cleaned_Data;

SELECT COUNT(*) AS TotalRows
FROM dbo.Cleaned_Data;

--Total Revenue--
SELECT SUM(Revenue) AS TotalRevenue
FROM dbo.Cleaned_Data;

--Total Orders--
SELECT COUNT(DISTINCT InvoiceNo) AS TotalOrders
FROM dbo.Cleaned_Data;

--Total Customers--
SELECT COUNT(DISTINCT CustomerID) AS TotalCustomers
FROM dbo.Cleaned_Data;

--Top 10 Products--
SELECT TOP 10
       Description,
       SUM(Revenue) AS Revenue
FROM dbo.Cleaned_Data
GROUP BY Description
ORDER BY Revenue DESC;

--Country-wise Revenue--
SELECT
       Country,
       SUM(Revenue) AS Revenue
FROM dbo.Cleaned_Data
GROUP BY Country
ORDER BY Revenue DESC;

--Monthly Sales Trend--
SELECT
       Year,
       Month,
       SUM(Revenue) AS Revenue
FROM dbo.Cleaned_Data
GROUP BY Year, Month
ORDER BY Year, Month;

--Best Sales Day--
SELECT
       DayName,
       SUM(Revenue) AS Revenue
FROM dbo.Cleaned_Data
GROUP BY DayName
ORDER BY Revenue DESC;

--Hourly Sales Trend--
SELECT
       Hour,
       SUM(Revenue) AS Revenue
FROM dbo.Cleaned_Data
GROUP BY Hour
ORDER BY Hour;

--Calculate RFM Metrics--
WITH CustomerRFM AS
(
    SELECT
        CustomerID,
        MAX(InvoiceDate) AS LastPurchaseDate,
        COUNT(DISTINCT InvoiceNo) AS Frequency,
        SUM(Revenue) AS Monetary
    FROM dbo.Cleaned_Data
    GROUP BY CustomerID
)

SELECT *
FROM CustomerRFM;

--Calculate Recency--
SELECT MAX(InvoiceDate)
FROM dbo.Cleaned_Data;

WITH CustomerRFM AS
(
    SELECT
        CustomerID,
        DATEDIFF(
            DAY,
            MAX(InvoiceDate),
            (SELECT MAX(InvoiceDate)
             FROM dbo.Cleaned_Data)
        ) AS Recency,
        COUNT(DISTINCT InvoiceNo) AS Frequency,
        SUM(Revenue) AS Monetary
    FROM dbo.Cleaned_Data
    GROUP BY CustomerID
)

SELECT *
FROM CustomerRFM;

--Create RFM Scores--
WITH CustomerRFM AS
(
    SELECT
        CustomerID,
        DATEDIFF(
            DAY,
            MAX(InvoiceDate),
            (SELECT MAX(InvoiceDate)
             FROM dbo.Cleaned_Data)
        ) AS Recency,
        COUNT(DISTINCT InvoiceNo) AS Frequency,
        SUM(Revenue) AS Monetary
    FROM dbo.Cleaned_Data
    GROUP BY CustomerID
),

RFMScore AS
(
    SELECT *,
        NTILE(5) OVER(ORDER BY Recency ASC) AS R_Score,
        NTILE(5) OVER(ORDER BY Frequency DESC) AS F_Score,
        NTILE(5) OVER(ORDER BY Monetary DESC) AS M_Score
    FROM CustomerRFM
)

SELECT *
FROM RFMScore;


--Create Customer Segments--
WITH CustomerRFM AS
(
    SELECT
        CustomerID,
        DATEDIFF(
            DAY,
            MAX(InvoiceDate),
            (SELECT MAX(InvoiceDate)
             FROM dbo.Cleaned_Data)
        ) AS Recency,
        COUNT(DISTINCT InvoiceNo) AS Frequency,
        SUM(Revenue) AS Monetary
    FROM dbo.Cleaned_Data
    GROUP BY CustomerID
),

RFMScore AS
(
    SELECT *,
        NTILE(5) OVER(ORDER BY Recency ASC) AS R_Score,
        NTILE(5) OVER(ORDER BY Frequency DESC) AS F_Score,
        NTILE(5) OVER(ORDER BY Monetary DESC) AS M_Score
    FROM CustomerRFM
)

SELECT
    CustomerID,
    Recency,
    Frequency,
    Monetary,
    R_Score,
    F_Score,
    M_Score,
    (R_Score + F_Score + M_Score) AS TotalScore
FROM RFMScore
ORDER BY TotalScore DESC;


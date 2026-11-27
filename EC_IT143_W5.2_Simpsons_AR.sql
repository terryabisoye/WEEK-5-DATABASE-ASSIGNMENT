--NAME:    EC_IT143_W5.2_Simpsons_AR.sql
--PURPOSE: Answer community analysis questions for the Simpsons dataset (Assignment 5.2).


--Answers household spending and financial analysis questions by joining Family_Data and Planet_Express.

USE Simpsons;
GO


-- Q1 (Author: Abisoye / AR):
-- Which household members account for the highest total spending and most frequent purchases by category?
-- To help the household manage monthly expenses, I need member names, job titles or relationships,
-- transaction dates, amounts, and categories joined from Family_Data and Planet_Express.

SELECT 
    f.Name AS Member_Name,
    f.Job_Title,
    p.Category,
    COUNT(*) AS Purchase_Count,
    SUM(p.Amount) AS Total_Spent,
    MIN(p.[Date]) AS First_Transaction_Date,
    MAX(p.[Date]) AS Latest_Transaction_Date
FROM dbo.Family_Data AS f
INNER JOIN dbo.Planet_Express AS p
    ON f.Member_ID = p.Card_Member
GROUP BY 
    f.Name,
    f.Job_Title,
    p.Category
ORDER BY 
    Total_Spent DESC,
    Purchase_Count DESC;
GO



-- Q2 (Author: Abisoye / AR):
-- How much is spent on essential categories like groceries compared to discretionary categories across each
-- family member? To identify areas where the family can save money, I need member names, relationship or job
-- details, transaction amounts, descriptions, and categories from both tables.

SELECT 
    f.Name AS Member_Name,
    f.Job_Title,
    CASE 
        WHEN p.Category IN ('Groceries', 'Utilities', 'Healthcare', 'Bills') THEN 'Essential'
        ELSE 'Discretionary / Other'
    END AS Spending_Type,
    p.Category,
    p.[Description] AS Transaction_Description,
    TRY_CAST(p.Amount AS MONEY) AS Transaction_Amount
FROM dbo.Family_Data AS f
INNER JOIN dbo.Planet_Express AS p
    ON f.Name = p.Card_Member   -- <-- Change to f.Member_ID = p.Card_Member ONLY if both columns hold the same ID format
ORDER BY 
    f.Name ASC,
    Spending_Type ASC,
    Transaction_Amount DESC;
GO



-- Q3 (Author: Abisoye / AR):
-- What are the largest individual card transactions by date and merchant description for each household member?
-- To review unusual or high-cost charges quickly, I need member names, job titles, transaction dates,
-- merchant descriptions, and transaction amounts from Family_Data and Planet_Express.
 
USE Simpsons;
GO

WITH RankedTransactions AS (
    SELECT 
        f.Name AS Member_Name,
        f.Job_Title,
        p.[Date] AS Transaction_Date,
        p.[Description] AS Merchant_Description,
        TRY_CAST(REPLACE(REPLACE(LTRIM(RTRIM(CAST(p.Amount AS VARCHAR(50)))), '$', ''), ',', '') AS DECIMAL(10,2)) AS Transaction_Amount,
        ROW_NUMBER() OVER (
            PARTITION BY f.Name 
            ORDER BY TRY_CAST(REPLACE(REPLACE(LTRIM(RTRIM(CAST(p.Amount AS VARCHAR(50)))), '$', ''), ',', '') AS DECIMAL(10,2)) DESC, p.[Date] DESC
        ) AS Member_Rank
    FROM dbo.Family_Data AS f
    INNER JOIN dbo.Planet_Express AS p
        ON f.Name = p.Card_Member
    WHERE TRY_CAST(REPLACE(REPLACE(LTRIM(RTRIM(CAST(p.Amount AS VARCHAR(50)))), '$', ''), ',', '') AS DECIMAL(10,2)) IS NOT NULL
)
SELECT 
    Member_Name,
    Job_Title,
    Transaction_Date,
    Merchant_Description,
    Transaction_Amount
FROM RankedTransactions
WHERE Member_Rank <= 3
ORDER BY 
    Member_Name ASC,
    Transaction_Amount DESC;
GO



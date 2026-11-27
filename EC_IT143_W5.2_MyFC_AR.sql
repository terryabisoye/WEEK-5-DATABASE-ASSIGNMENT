
--NAME:    EC_IT143_W5.2_MyFC_AR.sql
--PURPOSE: Answer community analysis questions for the MyFC dataset (Assignment 5.2).



--Answers business questions for the MyFC community using joins across player, team, position, and fact tables.


USE MyFC;
GO


-- Q1 (Author: Abisoye / AR):
-- Which players have the highest month-to-date salaries across each team and position group? To evaluate payroll
-- balance and squad costs, I need to see player names, team names, position descriptions, and month-to-date
-- salary amounts from the player, team, position, and player fact tables.

SELECT 
    pos.p_name AS Position_Description,
    p.pl_name AS Player_Name,
    f.mtd_salary AS MTD_Salary
FROM dbo.tblPlayerDim AS p
INNER JOIN dbo.tblTeamDim AS t
    ON p.t_id = t.t_id
INNER JOIN dbo.tblPositionDim AS pos
    ON p.p_id = pos.p_id
INNER JOIN dbo.tblPlayerFact AS f
    ON p.pl_id = f.pl_id
ORDER BY 
    f.mtd_salary DESC;
    
GO 
   


 
-- Q2 (Author: Abisoye / AR):
-- How do player salary totals compare across different squad roles or positions within the club? To support
-- roster planning and contract renewals, I need to view player IDs, player names, position labels, and salary
-- figures combined from the player dimension and player fact data.

SELECT 
    pos.p_name AS Position_Label,
    COUNT(DISTINCT p.pl_id) AS Player_Count,
    SUM(f.mtd_salary) AS Total_MTD_Salary,
    AVG(f.mtd_salary) AS Average_MTD_Salary
FROM dbo.tblPlayerDim AS p
INNER JOIN dbo.tblPositionDim AS pos
    ON p.p_id = pos.p_id
INNER JOIN dbo.tblPlayerFact AS f
    ON p.pl_id = f.pl_id
GROUP BY 
    pos.p_name
ORDER BY 
    Total_MTD_Salary DESC;
GO



-- Q3 (Author: Abisoye / AR):
-- Which active players show missing or unusually low salary entries in the current pay cycle? To catch payroll
-- errors before month-end close, I need to inspect player identifiers, player names, team details, and
-- month-to-date salary values across the player and fact tables.

SELECT 
    p.pl_id AS Player_ID,
    p.pl_name AS Player_Name,
    f.mtd_salary AS MTD_Salary
FROM dbo.tblPlayerDim AS p
LEFT JOIN dbo.tblTeamDim AS t
    ON p.t_id = t.t_id
LEFT JOIN dbo.tblPlayerFact AS f
    ON p.pl_id = f.pl_id
WHERE 
    f.mtd_salary IS NULL
    OR f.mtd_salary <= 0
ORDER BY 
    p.pl_name ASC;
GO







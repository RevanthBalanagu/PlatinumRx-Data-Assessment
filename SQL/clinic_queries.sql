---------------------------------------------------------
-- CLINIC MANAGEMENT SYSTEM SETUP
---------------------------------------------------------

-- 1. Create Clinics Table
CREATE TABLE clinics (
    cid VARCHAR(50) PRIMARY KEY,
    clinic_name VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100)
);

-- 2. Create Customer Table
CREATE TABLE customer (
    uid VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    mobile VARCHAR(15)
);

-- 3. Create Clinic Sales Table
CREATE TABLE clinic_sales (
    oid VARCHAR(50) PRIMARY KEY,
    uid VARCHAR(50),
    cid VARCHAR(50),
    amount DECIMAL(10, 2),
    datetime DATETIME,
    sales_channel VARCHAR(50)
);

-- 4. Create Expenses Table
CREATE TABLE expenses (
    eid VARCHAR(50) PRIMARY KEY,
    cid VARCHAR(50),
    description TEXT,
    amount DECIMAL(10, 2),
    datetime DATETIME
);

-- INSERT SAMPLE DATA [cite: 23, 25, 27, 29]
INSERT INTO clinics VALUES ('cnc-0100001', 'XYZ clinic', 'lorem', 'ipsum', 'dolor');
INSERT INTO customer VALUES ('bk-09f3e-95hj', 'Jon Doe', '97XXXXXXXX');
INSERT INTO clinic_sales VALUES ('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001', 24999, '2021-09-23 12:03:22', 'sodat');
INSERT INTO expenses VALUES ('exp-0100-00100', 'cnc-0100001', 'first-aid supplies', 557, '2021-09-23 07:36:48');

---------------------------------------------------------
-- CLINIC MANAGEMENT SYSTEM ANSWERS
---------------------------------------------------------

-- 1. Revenue from each sales channel in a given year (e.g., 2021)
SELECT sales_channel, SUM(amount) AS total_revenue
FROM clinic_sales
WHERE STRFTIME('%Y', datetime) = '2021'
GROUP BY sales_channel;

-- 2. Top 10 most valuable customers for 2021
SELECT c.name, SUM(cs.amount) AS total_spent
FROM clinic_sales cs
JOIN customer c ON cs.uid = c.uid
WHERE STRFTIME('%Y', cs.datetime) = '2021'
GROUP BY cs.uid
ORDER BY total_spent DESC
LIMIT 10;

-- 3. Month-wise Revenue, Expense, Profit, and Status for 2021
WITH MonthlyRev AS (
    SELECT STRFTIME('%m', datetime) AS month, SUM(amount) AS rev FROM clinic_sales GROUP BY month
),
MonthlyExp AS (
    SELECT STRFTIME('%m', datetime) AS month, SUM(amount) AS exp FROM expenses GROUP BY month
)
SELECT 
    r.month, r.rev AS revenue, COALESCE(e.exp, 0) AS expense, (r.rev - COALESCE(e.exp, 0)) AS profit,
    CASE WHEN (r.rev - COALESCE(e.exp, 0)) > 0 THEN 'profitable' ELSE 'not-profitable' END AS status
FROM MonthlyRev r
LEFT JOIN MonthlyExp e ON r.month = e.month;

-- 4. Most profitable clinic for each city in a given month (e.g., September)
SELECT city, clinic_name, MAX(profit)
FROM (
    SELECT cl.city, cl.clinic_name, SUM(cs.amount) AS profit
    FROM clinics cl
    JOIN clinic_sales cs ON cl.cid = cs.cid
    WHERE STRFTIME('%m', cs.datetime) = '09'
    GROUP BY cl.cid
) GROUP BY city;

-- 5. Second least profitable clinic for each state in a given month
WITH StateProfit AS (
    SELECT cl.state, cl.clinic_name, SUM(cs.amount) AS total_profit,
           RANK() OVER(PARTITION BY state ORDER BY SUM(cs.amount) ASC) as rnk
    FROM clinics cl
    JOIN clinic_sales cs ON cl.cid = cs.cid
    WHERE STRFTIME('%m', cs.datetime) = '09'
    GROUP BY cl.cid
)
SELECT state, clinic_name, total_profit FROM StateProfit WHERE rnk = 2;
-- =========================================
-- 04_Clinic_Queries.sql
-- Solutions for Part B (Questions 1–5)
-- =========================================

-- Replace :year_param with a specific year like 2021 if your DB
-- does not support bind-style parameters.


-- 1) Revenue from each sales channel in a given year

SELECT
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE EXTRACT(YEAR FROM datetime) = :year_param
GROUP BY sales_channel
ORDER BY total_revenue DESC;



-- 2) Top 10 most valuable customers for a given year

SELECT
    cs.uid,
    c.name,
    SUM(cs.amount) AS total_spent
FROM clinic_sales cs
JOIN customer c
    ON c.uid = cs.uid
WHERE EXTRACT(YEAR FROM cs.datetime) = :year_param
GROUP BY cs.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;



-- 3) Month wise revenue, expense, profit, status for a given year

WITH revenue_month AS (
    SELECT
        DATE_TRUNC('month', datetime) AS month_start,
        SUM(amount) AS revenue
    FROM clinic_sales
    WHERE EXTRACT(YEAR FROM datetime) = :year_param
    GROUP BY DATE_TRUNC('month', datetime)
),
expense_month AS (
    SELECT
        DATE_TRUNC('month', datetime) AS month_start,
        SUM(amount) AS expense
    FROM expenses
    WHERE EXTRACT(YEAR FROM datetime) = :year_param
    GROUP BY DATE_TRUNC('month', datetime)
),
combined AS (
    SELECT
        COALESCE(r.month_start, e.month_start) AS month_start,
        COALESCE(r.revenue, 0) AS revenue,
        COALESCE(e.expense, 0) AS expense
    FROM revenue_month r
    FULL OUTER JOIN expense_month e
        ON r.month_start = e.month_start
)
SELECT
    month_start,
    revenue,
    expense,
    (revenue - expense) AS profit,
    CASE
        WHEN (revenue - expense) > 0 THEN 'profitable'
        WHEN (revenue - expense) < 0 THEN 'not-profitable'
        ELSE 'break-even'
    END AS status
FROM combined
ORDER BY month_start;



-- 4) For each city find the most profitable clinic for a given month

-- Example: September 2021
WITH clinic_rev AS (
    SELECT
        c.cid,
        c.city,
        SUM(s.amount) AS revenue
    FROM clinic_sales s
    JOIN clinics c ON c.cid = s.cid
    WHERE s.datetime >= '2021-09-01'
      AND s.datetime <  '2021-10-01'
    GROUP BY c.cid, c.city
),
clinic_exp AS (
    SELECT
        c.cid,
        c.city,
        SUM(e.amount) AS expense
    FROM expenses e
    JOIN clinics c ON c.cid = e.cid
    WHERE e.datetime >= '2021-09-01'
      AND e.datetime <  '2021-10-01'
    GROUP BY c.cid, c.city
),
clinic_profit AS (
    SELECT
        COALESCE(r.cid, e.cid)  AS cid,
        COALESCE(r.city, e.city) AS city,
        COALESCE(r.revenue, 0)  AS revenue,
        COALESCE(e.expense, 0)  AS expense,
        COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit
    FROM clinic_rev r
    FULL OUTER JOIN clinic_exp e
        ON r.cid = e.cid
),
ranked AS (
    SELECT
        cp.*,
        RANK() OVER (PARTITION BY cp.city ORDER BY cp.profit DESC) AS rnk
    FROM clinic_profit cp
)
SELECT
    city,
    cid,
    profit
FROM ranked
WHERE rnk = 1
ORDER BY city;



-- 5) For each state find the second least profitable clinic for a given month

WITH clinic_rev AS (
    SELECT
        c.cid,
        c.state,
        SUM(s.amount) AS revenue
    FROM clinic_sales s
    JOIN clinics c ON c.cid = s.cid
    WHERE s.datetime >= '2021-09-01'
      AND s.datetime <  '2021-10-01'
    GROUP BY c.cid, c.state
),
clinic_exp AS (
    SELECT
        c.cid,
        c.state,
        SUM(e.amount) AS expense
    FROM expenses e
    JOIN clinics c ON c.cid = e.cid
    WHERE e.datetime >= '2021-09-01'
      AND e.datetime <  '2021-10-01'
    GROUP BY c.cid, c.state
),
clinic_profit AS (
    SELECT
        COALESCE(r.cid, e.cid)    AS cid,
        COALESCE(r.state, e.state) AS state,
        COALESCE(r.revenue, 0)    AS revenue,
        COALESCE(e.expense, 0)    AS expense,
        COALESCE(r.revenue, 0) - COALESCE(e.expense, 0) AS profit
    FROM clinic_rev r
    FULL OUTER JOIN clinic_exp e
        ON r.cid = e.cid
),
ranked AS (
    SELECT
        cp.*,
        DENSE_RANK() OVER (PARTITION BY cp.state ORDER BY cp.profit ASC) AS rnk
    FROM clinic_profit cp
)
SELECT
    state,
    cid,
    profit
FROM ranked
WHERE rnk = 2
ORDER BY state;

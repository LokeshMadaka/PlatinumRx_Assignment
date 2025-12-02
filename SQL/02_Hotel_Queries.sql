-- =========================================
-- 02_Hotel_Queries.sql
-- Solutions for Part A (Questions 1–5)
-- =========================================

-- 1) For every user, get user_id and last booked room_no

SELECT
    u.user_id,
    b_latest.room_no
FROM users u
LEFT JOIN (
    SELECT
        b.*,
        ROW_NUMBER() OVER (
            PARTITION BY b.user_id
            ORDER BY b.booking_date DESC
        ) AS rn
    FROM bookings b
) b_latest
    ON u.user_id = b_latest.user_id
   AND b_latest.rn = 1;


-- 2) booking_id and total billing amount for bookings created in November 2021

SELECT
    b.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM bookings b
JOIN booking_commercials bc
    ON b.booking_id = bc.booking_id
JOIN items i
    ON bc.item_id = i.item_id
WHERE b.booking_date >= '2021-11-01'
  AND b.booking_date <  '2021-12-01'
GROUP BY b.booking_id;


-- 3) bill_id and bill amount for bills raised in Oct 2021 with amount > 1000

SELECT
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i
    ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-10-01'
  AND bc.bill_date <  '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;



-- 4) Most ordered and least ordered item of each month of year 2021

WITH item_month AS (
    SELECT
        DATE_TRUNC('month', bc.bill_date) AS month_start,
        bc.item_id,
        SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    WHERE bc.bill_date >= '2021-01-01'
      AND bc.bill_date <  '2022-01-01'
    GROUP BY DATE_TRUNC('month', bc.bill_date), bc.item_id
),
ranked AS (
    SELECT
        im.*,
        RANK() OVER (PARTITION BY im.month_start ORDER BY im.total_qty DESC) AS rnk_desc,
        RANK() OVER (PARTITION BY im.month_start ORDER BY im.total_qty ASC)  AS rnk_asc
    FROM item_month im
)
-- Most ordered
SELECT
    r.month_start,
    'most_ordered' AS item_type,
    r.item_id,
    i.item_name,
    r.total_qty
FROM ranked r
JOIN items i ON i.item_id = r.item_id
WHERE r.rnk_desc = 1

UNION ALL

-- Least ordered
SELECT
    r.month_start,
    'least_ordered' AS item_type,
    r.item_id,
    i.item_name,
    r.total_qty
FROM ranked r
JOIN items i ON i.item_id = r.item_id
WHERE r.rnk_asc = 1
ORDER BY month_start, item_type;



-- 5) Customers with the second highest bill value of each month of year 2021

WITH bill_amounts AS (
    SELECT
        bc.bill_id,
        DATE_TRUNC('month', bc.bill_date) AS month_start,
        SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i ON i.item_id = bc.item_id
    WHERE bc.bill_date >= '2021-01-01'
      AND bc.bill_date <  '2022-01-01'
    GROUP BY bc.bill_id, DATE_TRUNC('month', bc.bill_date)
),
bill_ranked AS (
    SELECT
        ba.*,
        DENSE_RANK() OVER (PARTITION BY ba.month_start ORDER BY ba.bill_amount DESC) AS rnk
    FROM bill_amounts ba
)
SELECT
    br.month_start,
    br.bill_id,
    br.bill_amount,
    u.user_id,
    u.name
FROM bill_ranked br
JOIN booking_commercials bc
    ON bc.bill_id = br.bill_id
JOIN bookings b
    ON b.booking_id = bc.booking_id
JOIN users u
    ON u.user_id = b.user_id
WHERE br.rnk = 2
GROUP BY
    br.month_start, br.bill_id, br.bill_amount, u.user_id, u.name
ORDER BY br.month_start, br.bill_amount DESC;

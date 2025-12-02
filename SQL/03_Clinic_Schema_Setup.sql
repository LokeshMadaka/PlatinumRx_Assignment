-- =========================================
-- 03_Clinic_Schema_Setup.sql
-- Tables + sample data for Clinic system
-- =========================================

DROP TABLE IF EXISTS clinic_sales;
DROP TABLE IF EXISTS expenses;
DROP TABLE IF EXISTS clinics;
DROP TABLE IF EXISTS customer;

-- ======================
-- CLINICS
-- ======================
CREATE TABLE clinics (
    cid         VARCHAR(50) PRIMARY KEY,
    clinic_name VARCHAR(150),
    city        VARCHAR(100),
    state       VARCHAR(100),
    country     VARCHAR(100)
);

INSERT INTO clinics (cid, clinic_name, city, state, country) VALUES
('cnc-0100001', 'XYZ clinic', 'lorem', 'ipsum', 'dolor');
-- Add more clinics...


-- ======================
-- CUSTOMER
-- ======================
CREATE TABLE customer (
    uid     VARCHAR(50) PRIMARY KEY,
    name    VARCHAR(100),
    mobile  VARCHAR(20)
);

INSERT INTO customer (uid, name, mobile) VALUES
('bk-09f3e-95hj', 'Jon Doe', '97XXXXXXXX');
-- Add more customers...


-- ======================
-- CLINIC_SALES
-- ======================
CREATE TABLE clinic_sales (
    oid           VARCHAR(50) PRIMARY KEY,
    uid           VARCHAR(50) REFERENCES customer(uid),
    cid           VARCHAR(50) REFERENCES clinics(cid),
    amount        DECIMAL(12,2),
    datetime      TIMESTAMP,
    sales_channel VARCHAR(50)
);

INSERT INTO clinic_sales
    (oid, uid, cid, amount, datetime, sales_channel)
VALUES
('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001', 24999.00, '2021-09-23 12:03:22', 'sodat');
-- Add more sales...


-- ======================
-- EXPENSES
-- ======================
CREATE TABLE expenses (
    eid         VARCHAR(50) PRIMARY KEY,
    cid         VARCHAR(50) REFERENCES clinics(cid),
    description TEXT,
    amount      DECIMAL(12,2),
    datetime    TIMESTAMP
);

INSERT INTO expenses
    (eid, cid, description, amount, datetime)
VALUES
('exp-0100-00100', 'cnc-0100001', 'first-aid supplies', 557.00, '2021-09-23 07:36:48');
-- Add more expenses...


-- Helpful indexes
CREATE INDEX idx_clinic_sales_datetime ON clinic_sales(datetime);
CREATE INDEX idx_clinic_sales_sales_channel ON clinic_sales(sales_channel);
CREATE INDEX idx_expenses_datetime ON expenses(datetime);
CREATE INDEX idx_expenses_cid ON expenses(cid);

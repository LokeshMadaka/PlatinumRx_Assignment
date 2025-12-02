-- =========================================
-- 01_Hotel_Schema_Setup.sql
-- Tables + sample data for Hotel system
-- =========================================

-- Drop tables if they exist (for re-runs)
DROP TABLE IF EXISTS booking_commercials;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS items;
DROP TABLE IF EXISTS users;

-- ======================
-- USERS
-- ======================
CREATE TABLE users (
    user_id         VARCHAR(50) PRIMARY KEY,
    name            VARCHAR(100),
    phone_number    VARCHAR(20),
    mail_id         VARCHAR(255),
    billing_address TEXT
);

-- Sample data
INSERT INTO users (user_id, name, phone_number, mail_id, billing_address) VALUES
('21wrcxuy-67erfn', 'John Doe', '97XXXXXXXX', 'john.doe@example.com', 'XX, Street Y, ABC City');
-- Add more rows as needed...


-- ======================
-- BOOKINGS
-- ======================
CREATE TABLE bookings (
    booking_id   VARCHAR(50) PRIMARY KEY,
    booking_date TIMESTAMP,
    room_no      VARCHAR(50),
    user_id      VARCHAR(50) REFERENCES users(user_id)
);

-- Sample data
INSERT INTO bookings (booking_id, booking_date, room_no, user_id) VALUES
('bk-09f3e-95hj', '2021-09-23 07:36:48', 'rm-bhf9-aerjn', '21wrcxuy-67erfn');
-- Add more sample bookings...


-- ======================
-- ITEMS
-- ======================
CREATE TABLE items (
    item_id    VARCHAR(50) PRIMARY KEY,
    item_name  VARCHAR(100),
    item_rate  DECIMAL(10,2)
);

-- Sample data
INSERT INTO items (item_id, item_name, item_rate) VALUES
('itm-a9e8-q8fu', 'Tawa Paratha', 18.00),
('itm-a07vh-aer8', 'Mix Veg',      89.00);
-- Add more items...


-- ======================
-- BOOKING_COMMERCIALS
-- ======================
CREATE TABLE booking_commercials (
    id            VARCHAR(50) PRIMARY KEY,
    booking_id    VARCHAR(50) REFERENCES bookings(booking_id),
    bill_id       VARCHAR(50),
    bill_date     TIMESTAMP,
    item_id       VARCHAR(50) REFERENCES items(item_id),
    item_quantity DECIMAL(10,2)
);

-- Sample data
INSERT INTO booking_commercials
    (id, booking_id, bill_id, bill_date, item_id, item_quantity)
VALUES
('q34r-3q4o8-q34u', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a9e8-q8fu', 3),
('q3o4-ahf32-o2u4', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a07vh-aer8', 1);

-- Add more booking_commercials records...


-- Helpful indexes
CREATE INDEX idx_booking_commercials_bill_id   ON booking_commercials(bill_id);
CREATE INDEX idx_booking_commercials_bill_date ON booking_commercials(bill_date);
CREATE INDEX idx_bookings_user_id              ON bookings(user_id);
CREATE INDEX idx_bookings_booking_date         ON bookings(booking_date);

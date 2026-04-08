-- 1. Create the Users Table
CREATE TABLE users (
    user_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    phone_number VARCHAR(15),
    mail_id VARCHAR(100),
    billing_address TEXT
);

-- 2. Create the Bookings Table
CREATE TABLE bookings (
    booking_id VARCHAR(50) PRIMARY KEY,
    booking_date DATETIME,
    room_no VARCHAR(50),
    user_id VARCHAR(50)
);

-- 3. Create the Items Table
CREATE TABLE items (
    item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10, 2)
);

-- 4. Create the Booking Commercials Table
CREATE TABLE booking_commercials (
    id VARCHAR(50) PRIMARY KEY,
    booking_id VARCHAR(50),
    bill_id VARCHAR(50),
    bill_date DATETIME,
    item_id VARCHAR(50),
    item_quantity DECIMAL(10, 2)
);

-- Insert Sample User
INSERT INTO users VALUES ('21wrcxuy-67erfn', 'John Doe', '97XXXXXXXX', 'john.doe@example.com', 'XX, Street Y, ABC City');

-- Insert Sample Booking
INSERT INTO bookings VALUES ('bk-09f3e-95hj', '2021-09-23 07:36:48', 'rm-bhf9-aerjn', '21wrcxuy-67erfn');

-- Insert Sample Items
INSERT INTO items VALUES ('itm-a9e8-q8fu', 'Tawa Paratha', 18);
INSERT INTO items VALUES ('itm-a07vh-aer8', 'Mix Veg', 89);

-- Insert Sample Commercials
INSERT INTO booking_commercials VALUES ('q34r-3q408-q34u', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a9e8-q8fu', 3);
INSERT INTO booking_commercials VALUES ('q304-ahf32-02u4', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a07vh-aer8', 1);


-- Query 1: Get user_id and last booked room_no
SELECT u.user_id, b.room_no
FROM users u
JOIN bookings b ON u.user_id = b.user_id
WHERE b.booking_date = (
    SELECT MAX(booking_date) 
    FROM bookings 
    WHERE user_id = u.user_id
);

SELECT 
    bc.booking_id, 
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON bc.booking_id = b.booking_id
WHERE b.booking_date BETWEEN '2021-11-01' AND '2021-11-30 23:59:59'
GROUP BY bc.booking_id;


SELECT 
    bc.bill_id, 
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date BETWEEN '2021-10-01' AND '2021-10-31 23:59:59'
GROUP BY bc.bill_id
HAVING bill_amount > 1000;


WITH MonthlyOrders AS (
    SELECT 
        STRFTIME('%m', bill_date) AS month, 
        item_id, 
        SUM(item_quantity) AS total_qty
    FROM booking_commercials
    WHERE STRFTIME('%Y', bill_date) = '2021'
    GROUP BY month, item_id
)
SELECT month, item_id, total_qty, 'Most Ordered' AS status
FROM MonthlyOrders mo1
WHERE total_qty = (SELECT MAX(total_qty) FROM MonthlyOrders mo2 WHERE mo1.month = mo2.month)
UNION ALL
SELECT month, item_id, total_qty, 'Least Ordered' AS status
FROM MonthlyOrders mo3
WHERE total_qty = (SELECT MIN(total_qty) FROM MonthlyOrders mo4 WHERE mo3.month = mo4.month);

WITH MonthlyUserBills AS (
    SELECT 
        STRFTIME('%m', bc.bill_date) AS month,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS total_bill
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    JOIN bookings b ON bc.booking_id = b.booking_id
    WHERE STRFTIME('%Y', bc.bill_date) = '2021'
    GROUP BY month, b.user_id
),
RankedBills AS (
    SELECT *,
    DENSE_RANK() OVER(PARTITION BY month ORDER BY total_bill DESC) as rnk
    FROM MonthlyUserBills
)
SELECT month, user_id, total_bill
FROM RankedBills
WHERE rnk = 2;
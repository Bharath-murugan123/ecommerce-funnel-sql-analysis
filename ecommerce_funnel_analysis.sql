
CREATE DATABASE ecom_funnel_db;

USE ecom_funnel_db;

SHOW DATABASES;

CREATE TABLE users (
    user_id INT PRIMARY KEY,
    signup_date DATE NOT NULL,
    acquisition_channel VARCHAR(50),
    country VARCHAR(50)
);
SHOW TABLES;

INSERT INTO users
(user_id, signup_date, acquisition_channel, country)
VALUES
(1, '2026-01-05', 'Organic Search', 'India'),
(2, '2026-01-12', 'Paid Social', 'India'),
(3, '2026-01-20', 'Email', 'USA'),
(4, '2026-02-03', 'Paid Social', 'India'),
(5, '2026-02-14', 'Organic Search', 'UK'),
(6, '2026-02-22', 'Referral', 'India');

SELECT * FROM users;
SELECT *
FROM users
WHERE country = 'India';
SELECT *
FROM users
ORDER BY signup_date DESC;
SELECT COUNT(*) AS total_users
FROM users;

CREATE TABLE events (
    event_id INT PRIMARY KEY,
    user_id INT NOT NULL,
    session_id VARCHAR(50) NOT NULL,
    event_name VARCHAR(30) NOT NULL,
    event_time DATETIME NOT NULL,

    FOREIGN KEY (user_id)
        REFERENCES users(user_id)
);

INSERT INTO events VALUES
(101, 1, 's1', 'session_start', '2026-01-05 10:00:00'),
(102, 1, 's1', 'add_to_cart', '2026-01-05 10:03:00'),
(103, 1, 's1', 'checkout_start', '2026-01-05 10:06:00'),

(104, 2, 's2', 'session_start', '2026-01-12 14:00:00'),
(105, 2, 's2', 'add_to_cart', '2026-01-12 14:05:00'),

(106, 3, 's3', 'session_start', '2026-01-20 09:15:00'),
(107, 3, 's3', 'add_to_cart', '2026-01-20 09:20:00'),
(108, 3, 's3', 'checkout_start', '2026-01-20 09:25:00'),

(109, 4, 's4', 'session_start', '2026-02-03 18:00:00'),
(110, 4, 's4', 'add_to_cart', '2026-02-03 18:04:00'),
(111, 4, 's4', 'checkout_start', '2026-02-03 18:08:00'),

(112, 5, 's5', 'session_start', '2026-02-14 11:30:00'),

(113, 6, 's6', 'session_start', '2026-02-22 16:00:00'),
(114, 6, 's6', 'add_to_cart', '2026-02-22 16:05:00'),
(115, 6, 's6', 'checkout_start', '2026-02-22 16:10:00');
SELECT * FROM events;

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    user_id INT NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    order_amount DECIMAL(10,2) NOT NULL,
    created_at DATETIME NOT NULL,

    FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    CHECK (order_amount >= 0),
    CHECK (order_status IN ('completed', 'cancelled'))
);

INSERT INTO orders VALUES
(1001, 1, 'completed', 2499.00, '2026-01-05 10:10:00'),
(1002, 3, 'completed', 1800.00, '2026-01-20 09:30:00'),
(1003, 4, 'cancelled', 1299.00, '2026-02-03 18:12:00'),
(1004, 6, 'completed', 3200.00, '2026-02-22 16:15:00'),
(1005, 1, 'completed', 1999.00, '2026-02-10 12:12:00');

SELECT * FROM orders;

CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    paid_at DATETIME,

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    CHECK (payment_status IN ('success', 'failed'))
);

INSERT INTO payments VALUES
(501, 1001, 'success', '2026-01-05 10:10:05'),
(502, 1002, 'success', '2026-01-20 09:30:05'),
(503, 1003, 'failed', NULL),
(504, 1004, 'success', '2026-02-22 16:15:05'),
(505, 1005, 'success', '2026-02-10 12:12:05');

SELECT * FROM payments;

SELECT
    o.order_id,
    o.user_id,
    o.order_amount,
    o.order_status,
    p.payment_status
FROM orders o
INNER JOIN payments p
    ON o.order_id = p.order_id;

SELECT *
FROM orders o
INNER JOIN payments p
    ON o.order_id = p.order_id
WHERE p.payment_status = 'failed';

SELECT
    o.order_status,
    p.payment_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.order_amount) AS lost_revenue
FROM orders o
INNER JOIN payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'cancelled'
   OR p.payment_status = 'failed'
GROUP BY
    o.order_status,
    p.payment_status;

WITH funnel AS (
    SELECT
        COUNT(DISTINCT CASE
            WHEN event_name = 'session_start'
            THEN user_id END) AS visitors,

        COUNT(DISTINCT CASE
            WHEN event_name = 'add_to_cart'
            THEN user_id END) AS cart_users,

        COUNT(DISTINCT CASE
            WHEN event_name = 'checkout_start'
            THEN user_id END) AS checkout_users

    FROM events
),
paid AS (
    SELECT COUNT(DISTINCT o.user_id) AS paid_users
    FROM orders o
    JOIN payments p
        ON o.order_id = p.order_id
    WHERE o.order_status = 'completed'
      AND p.payment_status = 'success'
)
SELECT
    visitors,
    cart_users,
    checkout_users,
    paid_users,

    ROUND(cart_users * 100.0 / visitors, 2)
        AS cart_conversion_percent,

    ROUND(checkout_users * 100.0 / cart_users, 2)
        AS checkout_conversion_percent,

    ROUND(paid_users * 100.0 / checkout_users, 2)
        AS purchase_conversion_percent

FROM funnel
CROSS JOIN paid;

WITH paid_orders AS (
    SELECT
        o.user_id,
        DATE_FORMAT(p.paid_at, '%Y-%m-01') AS order_month
    FROM orders o
    JOIN payments p
        ON o.order_id = p.order_id
    WHERE o.order_status = 'completed'
      AND p.payment_status = 'success'
),

cohorts AS (
    SELECT
        user_id,
        MIN(order_month) AS cohort_month
    FROM paid_orders
    GROUP BY user_id
),

cohort_activity AS (
    SELECT
        c.cohort_month,
        po.order_month,
        TIMESTAMPDIFF(
            MONTH,
            c.cohort_month,
            po.order_month
        ) AS month_number,
        COUNT(DISTINCT po.user_id) AS active_users
    FROM cohorts c
    JOIN paid_orders po
        ON c.user_id = po.user_id
    GROUP BY
        c.cohort_month,
        po.order_month
),

cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS total_users
    FROM cohorts
    GROUP BY cohort_month
)

SELECT
    ca.cohort_month,
    ca.month_number,
    ca.active_users,
    cs.total_users,
    ROUND(
        ca.active_users * 100.0 / cs.total_users,
        2
    ) AS retention_percentage
FROM cohort_activity ca
JOIN cohort_sizes cs
    ON ca.cohort_month = cs.cohort_month
ORDER BY
    ca.cohort_month,
    ca.month_number;

CREATE VIEW customer_order_summary AS
SELECT
    u.user_id,
    u.country,
    o.order_id,
    o.order_amount,
    o.order_status,
    p.payment_status
FROM users u
JOIN orders o
    ON u.user_id = o.user_id
JOIN payments p
    ON o.order_id = p.order_id;

SELECT * FROM customer_order_summary;

CREATE VIEW successful_revenue AS
SELECT
    SUM(o.order_amount) AS total_revenue,
    COUNT(DISTINCT o.order_id) AS successful_orders
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'completed'
AND p.payment_status = 'success';
SELECT * FROM successful_revenue;

CREATE INDEX idx_events_user_time
ON events(user_id, event_time);

CREATE INDEX idx_orders_user_status
ON orders(user_id, order_status);
SHOW INDEX FROM events;
SHOW INDEX FROM orders;

-- Check duplicate user IDs
SELECT user_id, COUNT(*)
FROM users
GROUP BY user_id
HAVING COUNT(*) > 1;

-- Check payments without a valid order
SELECT p.*
FROM payments p
LEFT JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Check missing customer acquisition channels
SELECT *
FROM users
WHERE acquisition_channel IS NULL;
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT CASE
        WHEN o.order_status = 'completed'
         AND p.payment_status = 'success'
        THEN o.user_id
    END) AS paying_users,
    COALESCE(SUM(CASE
        WHEN o.order_status = 'completed'
         AND p.payment_status = 'success'
        THEN o.order_amount
        ELSE 0
    END), 0) AS total_revenue
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id
LEFT JOIN payments p ON o.order_id = p.order_id
GROUP BY u.acquisition_channel
ORDER BY total_revenue DESC;
SELECT
    DATE_FORMAT(o.created_at, '%Y-%m') AS revenue_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.order_amount) AS monthly_revenue
FROM orders o
INNER JOIN payments p
    ON o.order_id = p.order_id
WHERE o.order_status = 'completed'
  AND p.payment_status = 'success'
GROUP BY DATE_FORMAT(o.created_at, '%Y-%m')
ORDER BY revenue_month;
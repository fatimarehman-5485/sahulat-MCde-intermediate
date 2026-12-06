USE SahulatDB;
GO

-- Q1: Monthly Bookings
-- Calculate the total number of bookings for each month.

SELECT
    YEAR(booked_at) AS booking_year,
    MONTH(booked_at) AS booking_month,
    COUNT(*) AS total_bookings
FROM dbo.bookings
GROUP BY
    YEAR(booked_at),
    MONTH(booked_at)
ORDER BY
    booking_year,
    booking_month;


-- Q2: Top 10 services, revenue payments table 
SELECT TOP 10 s.service_name,
       SUM(p.amount_pkr) AS revenue_pkr
FROM payments p
JOIN bookings b ON p.booking_id = b.booking_id
JOIN services s ON b.service_id = s.service_id
GROUP BY s.service_name
ORDER BY revenue_pkr DESC;


-- Q3: Booking by Status
SELECT status,
       COUNT(*) AS total_bookings
FROM bookings
GROUP BY status
ORDER BY total_bookings DESC;

-- Q4: Customer and Revenue per Area
SELECT c.area,
       COUNT(DISTINCT c.customer_id) AS customers,
       SUM(p.amount_pkr) AS revenue_pkr
FROM customers c
LEFT JOIN bookings b ON c.customer_id = b.customer_id
LEFT JOIN payments p ON b.booking_id = p.booking_id
GROUP BY c.area
ORDER BY revenue_pkr DESC;


-- Q5: Average Rating per Category
SELECT s.category,
       AVG(1.0 * r.rating) AS avg_rating,
       COUNT(*) AS review_count
FROM reviews r
JOIN bookings b ON r.booking_id = b.booking_id
JOIN services s ON b.service_id = s.service_id
GROUP BY s.category
HAVING COUNT(*) >= 50
ORDER BY avg_rating DESC;

--Q6: Payment method share aur average amount(hr payment method ka share and their average amount)
SELECT method,
       COUNT(*) AS payments_count,
       100.0 * COUNT(*) / (SELECT COUNT(*) FROM payments) AS share_pct,
       AVG(1.0 * amount_pkr) AS avg_amount_pkr
FROM payments
GROUP BY method
ORDER BY payments_count DESC;

-- Q7:Average days from booking to scheduled date per area.
SELECT area,
       AVG(1.0 * DATEDIFF(DAY, booked_at, scheduled_for)) AS avg_days
FROM bookings
GROUP BY area
ORDER BY avg_days DESC;

--Q8: Top 10 providers by revenue with average rating.
SELECT TOP 10 pr.provider_id,
       pr.provider_name,
       SUM(p.amount_pkr) AS revenue_pkr,
       AVG(1.0 * r.rating) AS avg_rating
FROM providers pr
JOIN bookings b ON pr.provider_id = b.provider_id
LEFT JOIN payments p ON b.booking_id = p.booking_id
LEFT JOIN reviews r ON b.booking_id = r.booking_id
GROUP BY pr.provider_id, pr.provider_name
ORDER BY revenue_pkr DESC;

--Q9 : Monthly revenue with month-over-month growth %.
SELECT FORMAT(paid_at, 'yyyy-MM') AS month,
       SUM(amount_pkr) AS revenue_pkr,
       100.0 * (SUM(amount_pkr) - LAG(SUM(amount_pkr)) OVER (ORDER BY FORMAT(paid_at, 'yyyy-MM')))
             / LAG(SUM(amount_pkr)) OVER (ORDER BY FORMAT(paid_at, 'yyyy-MM')) AS mom_growth_pct
FROM payments
GROUP BY FORMAT(paid_at, 'yyyy-MM')
ORDER BY month;

--Q10 :Top 3 services by revenue within each area (window function).
SELECT area, service_name, revenue_pkr, rank_in_area
FROM (
    SELECT b.area,
           s.service_name,
           SUM(p.amount_pkr) AS revenue_pkr,
           ROW_NUMBER() OVER (PARTITION BY b.area ORDER BY SUM(p.amount_pkr) DESC) AS rank_in_area
    FROM payments p
    JOIN bookings b ON p.booking_id = b.booking_id
    JOIN services s ON b.service_id = s.service_id
    GROUP BY b.area, s.service_name
) t
WHERE rank_in_area <= 3
ORDER BY area, rank_in_area;

--Q11 Average quoted price per category.

SELECT s.category,
       AVG(1.0 * b.quoted_price_pkr) AS avg_quoted_price_pkr
FROM bookings b
JOIN services s ON b.service_id = s.service_id
GROUP BY s.category
ORDER BY avg_quoted_price_pkr DESC;

--Q 12: Customers with more than 10 bookings.
SELECT c.customer_id,
       c.full_name,
       COUNT(*) AS total_bookings
FROM bookings b
JOIN customers c ON b.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(*) > 10
ORDER BY total_bookings DESC;

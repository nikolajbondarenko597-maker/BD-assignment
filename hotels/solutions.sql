Task 1
SELECT 
    c.name,
    c.email,
    c.phone,
    COUNT(b.ID_booking) AS total_bookings,
    GROUP_CONCAT(DISTINCT h.name ORDER BY h.name SEPARATOR ', ') AS hotels,
    ROUND(AVG(DATEDIFF(b.check_out_date, b.check_in_date)), 4) AS avg_stay
FROM Customer c
JOIN Booking b ON c.ID_customer = b.ID_customer
JOIN Room r ON b.ID_room = r.ID_room
JOIN Hotel h ON r.ID_hotel = h.ID_hotel
GROUP BY c.ID_customer, c.name, c.email, c.phone
HAVING COUNT(b.ID_booking) > 2 
   AND COUNT(DISTINCT h.ID_hotel) > 1
ORDER BY total_bookings DESC;

Task 2
SELECT 
    c.ID_customer,
    c.name,
    COUNT(b.ID_booking) AS total_bookings,
    SUM(r.price) AS total_spent,
    COUNT(DISTINCT h.ID_hotel) AS unique_hotels
FROM Customer c
JOIN Booking b ON c.ID_customer = b.ID_customer
JOIN Room r ON b.ID_room = r.ID_room
JOIN Hotel h ON r.ID_hotel = h.ID_hotel
GROUP BY c.ID_customer, c.name
HAVING COUNT(b.ID_booking) > 2 
   AND COUNT(DISTINCT h.ID_hotel) > 1 
   AND SUM(r.price) > 500
ORDER BY total_spent ASC;

Task 3
WITH HotelCategories AS (
    SELECT 
        h.ID_hotel, 
        h.name AS hotel_name,
        CASE 
            WHEN AVG(r.price) < 175 THEN 'Дешевый'
            WHEN AVG(r.price) BETWEEN 175 AND 300 THEN 'Средний'
            ELSE 'Дорогой'
        END AS category,
        CASE 
            WHEN AVG(r.price) < 175 THEN 1
            WHEN AVG(r.price) BETWEEN 175 AND 300 THEN 2
            ELSE 3
        END AS priority
    FROM Hotel h
    JOIN Room r ON h.ID_hotel = r.ID_hotel
    GROUP BY h.ID_hotel, h.name
),
CustomerPrefs AS (
    SELECT 
        c.ID_customer,
        c.name,
        GROUP_CONCAT(DISTINCT hc.hotel_name ORDER BY hc.hotel_name SEPARATOR ',') AS visited_hotels,
        MAX(hc.priority) AS max_priority
    FROM Customer c
    JOIN Booking b ON c.ID_customer = b.ID_customer
    JOIN Room rm ON b.ID_room = rm.ID_room
    JOIN HotelCategories hc ON rm.ID_hotel = hc.ID_hotel
    GROUP BY c.ID_customer, c.name
)
SELECT 
    ID_customer,
    name,
    CASE max_priority 
        WHEN 3 THEN 'Дорогой' 
        WHEN 2 THEN 'Средний' 
        WHEN 1 THEN 'Дешевый' 
    END AS preferred_hotel_type,
    visited_hotels
FROM CustomerPrefs
ORDER BY max_priority ASC;
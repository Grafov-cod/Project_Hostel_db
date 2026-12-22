-- Представления (VIEW) базы данных hotel_db

USE hotel_db;

-- 1. VIEW для связанных сущностей: полная информация о бронировании
CREATE OR REPLACE VIEW vw_booking_details AS
SELECT
    b.booking_id,
    g.full_name AS guest_name,
    g.phone AS guest_phone,
    r.room_number,
    rt.name AS room_type,
    e.full_name AS employee_name,
    b.check_in_date,
    b.check_out_date,
    b.status,
    b.total_price
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
JOIN rooms r ON b.room_id = r.room_id
JOIN room_types rt ON r.room_type_id = rt.room_type_id
JOIN employees e ON b.employee_id = e.employee_id;

-- 2. VIEW аналитический: сводка по типам номеров
CREATE OR REPLACE VIEW vw_room_type_stats AS
SELECT
    rt.name AS room_type,
    COUNT(b.booking_id) AS bookings_count,
    COALESCE(SUM(b.total_price), 0) AS total_revenue,
    COALESCE(ROUND(AVG(b.total_price), 2), 0) AS avg_booking_price
FROM room_types rt
LEFT JOIN rooms r ON r.room_type_id = rt.room_type_id
LEFT JOIN bookings b ON b.room_id = r.room_id
GROUP BY rt.room_type_id, rt.name;

-- Проверка работы VIEW
SELECT * FROM vw_booking_details ORDER BY booking_id;
SELECT * FROM vw_room_type_stats ORDER BY total_revenue DESC;
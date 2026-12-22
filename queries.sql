-- 8 проверочных SQL-запросов базы данных hotel_db

USE hotel_db;

-- 1. Выборка с WHERE и ORDER BY: подтверждённые бронирования по дате заезда
SELECT booking_id, check_in_date, check_out_date, total_price
FROM bookings
WHERE status = 'confirmed'
ORDER BY check_in_date DESC;

-- 2. Фильтрация по нескольким условиям, LIKE и IN
SELECT guest_id, full_name, email
FROM guests
WHERE email LIKE '%@mail.ru'
  AND phone LIKE '+7901%'
  AND guest_id IN (1, 2, 3, 4, 5)
ORDER BY full_name;

-- 3. JOIN двух таблиц: бронирования + имена гостей
SELECT
    b.booking_id,
    g.full_name AS guest_name,
    b.check_in_date,
    b.status,
    b.total_price
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
ORDER BY b.booking_id;

-- 4. JOIN трёх и более таблиц: бронь + гость + номер + тип номера + сотрудник
SELECT
    b.booking_id,
    g.full_name AS guest_name,
    r.room_number,
    rt.name AS room_type,
    e.full_name AS manager_name,
    b.status
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
JOIN rooms r ON b.room_id = r.room_id
JOIN room_types rt ON r.room_type_id = rt.room_type_id
JOIN employees e ON b.employee_id = e.employee_id
ORDER BY b.booking_id;

-- 5. Агрегирование с GROUP BY: количество броней и сумма по каждому статусу
SELECT
    status,
    COUNT(*) AS bookings_count,
    SUM(total_price) AS total_sum
FROM bookings
GROUP BY status
ORDER BY bookings_count DESC;

-- 6. Отбор групп с HAVING: сотрудники, у которых сумма броней больше 30000
SELECT
    e.full_name AS employee_name,
    COUNT(b.booking_id) AS bookings_count,
    SUM(b.total_price) AS total_sum
FROM employees e
JOIN bookings b ON b.employee_id = e.employee_id
GROUP BY e.employee_id, e.full_name
HAVING SUM(b.total_price) > 30000
ORDER BY total_sum DESC;

-- 7. Подзапрос: гости, которые бронировали номера типа «Люкс»
SELECT guest_id, full_name, phone
FROM guests
WHERE guest_id IN (
    SELECT b.guest_id
    FROM bookings b
    JOIN rooms r ON b.room_id = r.room_id
    WHERE r.room_type_id = 3
)
ORDER BY full_name;

-- 8. Демонстрация INSERT, UPDATE, DELETE
-- 8.1 INSERT: добавляем новую услугу
INSERT INTO services (service_id, name, price, description)
VALUES (99, 'Тестовая услуга', 100.00, 'Временная запись для демонстрации');

-- 8.2 UPDATE: меняем цену и описание
UPDATE services
SET price = 150.00, description = 'Обновлённая тестовая запись'
WHERE service_id = 99;

-- Проверяем
SELECT * FROM services WHERE service_id = 99;

-- 8.3 DELETE: удаляем тестовую запись
DELETE FROM services WHERE service_id = 99;


-- ДЕМОНСТРАЦИЯ ОГРАНИЧЕНИЙ

-- Ошибка CHECK: дата выезда раньше даты заезда
INSERT INTO bookings (guest_id, room_id, employee_id, check_in_date, check_out_date, status, total_price)
VALUES (1, 1, 1, '2026-12-20', '2026-12-15', 'new', 5000.00);

-- Ошибка CHECK: недопустимый статус
INSERT INTO bookings (guest_id, room_id, employee_id, check_in_date, check_out_date, status, total_price)
VALUES (1, 1, 1, '2026-12-20', '2026-12-22', 'unknown_status', 5000.00);

-- Ошибка FK: гостя с id=999 не существует
INSERT INTO bookings (guest_id, room_id, employee_id, check_in_date, check_out_date, status, total_price)
VALUES (999, 1, 1, '2026-12-20', '2026-12-22', 'new', 5000.00);

-- Ошибка UNIQUE: номер комнаты '101' уже есть
INSERT INTO rooms (room_number, floor, room_type_id, status)
VALUES ('101', 1, 1, 'free');

-- Ошибка UNIQUE: услуга с таким названием уже есть
INSERT INTO services (name, price)
VALUES ('Завтрак', 700.00);
-- Система учета бронирования и обслуживания гостиницы "Гостиница"
-- База данных hotel_db: структура таблиц

CREATE DATABASE IF NOT EXISTS hotel_db;
USE hotel_db;

DROP TABLE IF EXISTS booking_status_history;
DROP TABLE IF EXISTS booking_services;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS guests;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS room_types;

-- 1. Типы номеров
CREATE TABLE room_types (
    room_type_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE,
    capacity INT NOT NULL CHECK (capacity > 0),
    base_price DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (base_price >= 0),
    description TEXT
);

-- 2. Номера 
CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_number VARCHAR(10) NOT NULL UNIQUE,
    floor INT NOT NULL,
    room_type_id INT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'free',
    FOREIGN KEY (room_type_id) REFERENCES room_types(room_type_id),
    CHECK (status IN ('free', 'occupied', 'cleaning'))
);

-- 3. Гости 
CREATE TABLE guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    passport VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(100)
);

-- 4. Сотрудники 
CREATE TABLE employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(150) NOT NULL,
    position VARCHAR(30) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    hired_at DATE DEFAULT (CURRENT_DATE),
    CHECK (position IN ('admin', 'senior_admin', 'housekeeper'))
);

-- 5. Услуги 
CREATE TABLE services (
    service_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (price >= 0),
    description TEXT
);

-- 6. Бронирования
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT NOT NULL,
    room_id INT NOT NULL,
    employee_id INT NOT NULL,
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'new',
    total_price DECIMAL(10,2) NOT NULL DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id),
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    CHECK (check_out_date > check_in_date),
    CHECK (status IN ('new', 'confirmed', 'checked_in', 'checked_out', 'cancelled'))
);

-- 7. Услуги в бронировании 
CREATE TABLE booking_services (
    booking_service_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    service_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES services(service_id),
    UNIQUE (booking_id, service_id)
);

-- 8. История статусов 
CREATE TABLE booking_status_history (
    history_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    old_status VARCHAR(20),
    new_status VARCHAR(20) NOT NULL,
    changed_by INT NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE,
    FOREIGN KEY (changed_by) REFERENCES employees(employee_id)
);
-- ═══════════════════════════════════════════════════════════
--  Car Rental — Full Database Schema
--  Run: mysql -u root -p < schema.sql
-- ═══════════════════════════════════════════════════════════

CREATE DATABASE IF NOT EXISTS car_rental
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE car_rental;

-- ── 1. DEPARTMENT ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS department (
    id            INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    name          VARCHAR(100)    NOT NULL UNIQUE,
    location      VARCHAR(150)    NOT NULL,
    phone         VARCHAR(20)         NULL,
    created_at    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ── 2. AGENTS ────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS agents (
    id              INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    department_id   INT UNSIGNED        NULL,
    username        VARCHAR(50)     NOT NULL UNIQUE,
    email           VARCHAR(150)    NOT NULL UNIQUE,
    phone           VARCHAR(20)     NOT NULL,
    date_of_birth   DATE            NOT NULL,
    password_hash   VARCHAR(255)    NOT NULL,
    is_active       TINYINT(1)      NOT NULL DEFAULT 1,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP
                                            ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_agent_username    (username),
    INDEX idx_agent_email       (email),
    INDEX idx_agent_department  (department_id),
    CONSTRAINT fk_agent_department
        FOREIGN KEY (department_id) REFERENCES department(id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ── 3. CUSTOMERS ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS customers (
    id              INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    first_name      VARCHAR(80)     NOT NULL,
    last_name       VARCHAR(80)     NOT NULL,
    email           VARCHAR(150)    NOT NULL UNIQUE,
    phone           VARCHAR(20)     NOT NULL,
    date_of_birth   DATE            NOT NULL,
    license_number  VARCHAR(50)     NOT NULL UNIQUE,
    address         VARCHAR(255)        NULL,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP
                                            ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_customer_email    (email),
    INDEX idx_customer_license  (license_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ── 4. CARS ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS cars (
    id              INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    department_id   INT UNSIGNED        NULL,
    make            VARCHAR(60)     NOT NULL,
    model           VARCHAR(60)     NOT NULL,
    year            YEAR            NOT NULL,
    color           VARCHAR(40)     NOT NULL,
    plate_number    VARCHAR(20)     NOT NULL UNIQUE,
    category        ENUM('economy','standard','suv','luxury','van')
                                    NOT NULL DEFAULT 'standard',
    daily_rate      DECIMAL(8,2)    NOT NULL,
    is_available    TINYINT(1)      NOT NULL DEFAULT 1,
    mileage         INT UNSIGNED    NOT NULL DEFAULT 0,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP
                                            ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_car_plate         (plate_number),
    INDEX idx_car_available     (is_available),
    INDEX idx_car_department    (department_id),
    CONSTRAINT fk_car_department
        FOREIGN KEY (department_id) REFERENCES department(id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ── 5. BOOKINGS ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bookings (
    id              INT UNSIGNED    NOT NULL AUTO_INCREMENT,
    agent_id        INT UNSIGNED    NOT NULL,
    customer_id     INT UNSIGNED    NOT NULL,
    car_id          INT UNSIGNED    NOT NULL,
    start_date      DATE            NOT NULL,
    end_date        DATE            NOT NULL,
    total_price     DECIMAL(10,2)   NOT NULL DEFAULT 0.00,
    status          ENUM('pending','confirmed','active','completed','cancelled')
                                    NOT NULL DEFAULT 'pending',
    notes           TEXT                NULL,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP
                                            ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    INDEX idx_booking_agent     (agent_id),
    INDEX idx_booking_customer  (customer_id),
    INDEX idx_booking_car       (car_id),
    INDEX idx_booking_status    (status),
    INDEX idx_booking_dates     (start_date, end_date),
    CONSTRAINT fk_booking_agent
        FOREIGN KEY (agent_id)    REFERENCES agents(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_booking_customer
        FOREIGN KEY (customer_id) REFERENCES customers(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_booking_car
        FOREIGN KEY (car_id)      REFERENCES cars(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_booking_dates CHECK (end_date > start_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ═══════════════════════════════════════════════════════════
--  Car Rental — Seed Data (realistic dummy records)
--  Run AFTER schema.sql:  mysql -u root -p car_rental < seed.sql
-- ═══════════════════════════════════════════════════════════

USE car_rental;

-- ── DEPARTMENT ───────────────────────────────────────────
INSERT INTO department (name, location, phone) VALUES
('Operations',      'Main Branch — Downtown',    '+1-555-0101'),
('Sales',           'Airport Branch',            '+1-555-0102'),
('Customer Service','North Side Office',         '+1-555-0103'),
('Logistics',       'South Depot',               '+1-555-0104');


-- ── AGENTS ───────────────────────────────────────────────
-- Passwords are bcrypt hashes of "Password1!" (cost 12)
-- In production agents register via signup form; these are test accounts
INSERT INTO agents (department_id, username, email, phone, date_of_birth, password_hash) VALUES
(1, 'sarah_ops',   'sarah@carrental.com',   '+1-555-1001', '1990-04-12',
 '$2y$12$eImiTXuWVxfM37uY4JANjOe5XIfpzVEBbS5l5KBzFHYNu3m.5dm6y'),
(2, 'john_sales',  'john@carrental.com',    '+1-555-1002', '1985-08-23',
 '$2y$12$eImiTXuWVxfM37uY4JANjOe5XIfpzVEBbS5l5KBzFHYNu3m.5dm6y'),
(3, 'linda_cs',    'linda@carrental.com',   '+1-555-1003', '1993-01-30',
 '$2y$12$eImiTXuWVxfM37uY4JANjOe5XIfpzVEBbS5l5KBzFHYNu3m.5dm6y'),
(4, 'mike_log',    'mike@carrental.com',    '+1-555-1004', '1988-11-05',
 '$2y$12$eImiTXuWVxfM37uY4JANjOe5XIfpzVEBbS5l5KBzFHYNu3m.5dm6y'),
(1, 'emma_ops2',   'emma@carrental.com',    '+1-555-1005', '1995-07-17',
 '$2y$12$eImiTXuWVxfM37uY4JANjOe5XIfpzVEBbS5l5KBzFHYNu3m.5dm6y');


-- ── CUSTOMERS ────────────────────────────────────────────
INSERT INTO customers (first_name, last_name, email, phone, date_of_birth, license_number, address) VALUES
('James',   'Carter',   'james.carter@email.com',   '+1-555-2001', '1987-03-14', 'DL-001-JC87', '12 Oak Street, Springfield'),
('Maria',   'Gonzalez', 'maria.g@email.com',        '+1-555-2002', '1992-06-28', 'DL-002-MG92', '45 Maple Ave, Riverside'),
('David',   'Kim',      'david.kim@email.com',       '+1-555-2003', '1980-12-01', 'DL-003-DK80', '7 Pine Road, Lakewood'),
('Sophie',  'Dubois',   'sophie.dubois@email.com',  '+1-555-2004', '1995-09-19', 'DL-004-SD95', '88 Cedar Blvd, Hilltop'),
('Carlos',  'Mendez',   'carlos.m@email.com',        '+1-555-2005', '1983-05-07', 'DL-005-CM83', '3 Birch Lane, Westfield'),
('Aisha',   'Rahman',   'aisha.r@email.com',         '+1-555-2006', '1998-02-22', 'DL-006-AR98', '21 Elm Close, Northgate'),
('Patrick', 'Murphy',   'p.murphy@email.com',        '+1-555-2007', '1975-10-30', 'DL-007-PM75', '56 Walnut Drive, Eastport'),
('Yuki',    'Tanaka',   'yuki.t@email.com',          '+1-555-2008', '1990-08-11', 'DL-008-YT90', '9 Ash Court, Bayside');


-- ── CARS ─────────────────────────────────────────────────
INSERT INTO cars (department_id, make, model, year, color, plate_number, category, daily_rate, is_available, mileage) VALUES
(1, 'Toyota',     'Corolla',     2021, 'White',      'TN-1001', 'economy',  45.00, 1, 32000),
(1, 'Honda',      'Civic',       2022, 'Silver',     'TN-1002', 'economy',  48.00, 1, 18500),
(2, 'Ford',       'Mustang',     2023, 'Red',        'TN-1003', 'standard', 95.00, 1,  5200),
(2, 'Chevrolet',  'Malibu',      2021, 'Black',      'TN-1004', 'standard', 70.00, 0, 41000),
(3, 'BMW',        'X5',          2022, 'Midnight Blue','TN-1005','suv',    140.00, 1,  9800),
(3, 'Toyota',     'RAV4',        2023, 'Pearl White', 'TN-1006', 'suv',     110.00, 1,  3100),
(4, 'Mercedes',   'E-Class',     2023, 'Obsidian',   'TN-1007', 'luxury',  200.00, 1,  1200),
(4, 'Audi',       'A6',          2022, 'Glacier White','TN-1008','luxury', 185.00, 0, 14300),
(1, 'Ford',       'Transit',     2021, 'White',      'TN-1009', 'van',      90.00, 1, 55000),
(2, 'Volkswagen', 'Transporter', 2022, 'Grey',       'TN-1010', 'van',      95.00, 1, 27000);


-- ── BOOKINGS ─────────────────────────────────────────────
INSERT INTO bookings (agent_id, customer_id, car_id, start_date, end_date, total_price, status, notes) VALUES
(1, 1, 1, '2026-04-01', '2026-04-05',  180.00, 'completed', 'Returned on time, no damage.'),
(2, 2, 3, '2026-04-10', '2026-04-14',  380.00, 'completed', 'Customer requested GPS add-on.'),
(3, 3, 5, '2026-04-20', '2026-04-25',  700.00, 'completed', NULL),
(1, 4, 2, '2026-05-01', '2026-05-03',   96.00, 'confirmed', NULL),
(2, 5, 6, '2026-05-05', '2026-05-10',  550.00, 'confirmed', 'Extra driver added.'),
(3, 6, 7, '2026-05-06', '2026-05-08',  400.00, 'active',    'VIP client — priority service.'),
(4, 7, 9, '2026-05-08', '2026-05-12',  360.00, 'pending',   'Awaiting deposit confirmation.'),
(5, 8, 10,'2026-05-15', '2026-05-20',  475.00, 'pending',   NULL);
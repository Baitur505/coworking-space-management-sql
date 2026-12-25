-- 1. Membership Plans
CREATE TABLE plans (
    plan_id         SERIAL PRIMARY KEY,
    plan_name       VARCHAR(40) NOT NULL UNIQUE,
    monthly_fee     NUMERIC(8, 1) NOT NULL CHECK (monthly_fee >= 0),
    description     TEXT NOT NULL
);

-- 2. Buildings
CREATE TABLE buildings (
    building_id     SERIAL PRIMARY KEY,
    address         VARCHAR(120) NOT NULL UNIQUE,
    district        VARCHAR(120) NOT NULL,
    open_time       TIME NOT NULL DEFAULT '09:00',
    close_time      TIME NOT NULL DEFAULT '21:00'
);

-- 3. Rooms & Desks
CREATE TABLE spaces (
    space_id        SERIAL PRIMARY KEY,
    building_id     INT NOT NULL REFERENCES buildings(building_id) ON DELETE CASCADE,
    floor_number    INT NOT NULL CHECK (floor_number BETWEEN 1 AND 3),
    room_number     VARCHAR(40) NOT NULL,
    space_type      VARCHAR(20) NOT NULL CHECK (space_type IN ('DESK', 'ROOM')),
    hourly_rate     NUMERIC(8, 1) NOT NULL CHECK (hourly_rate > 0),
    features        TEXT NOT NULL DEFAULT '',
    UNIQUE (building_id, floor_number, room_number)
);

-- 4. Members (password_hash removed)
CREATE TABLE members (
    member_id       SERIAL PRIMARY KEY,
    first_name      VARCHAR(60) NOT NULL,
    last_name       VARCHAR(60) NOT NULL,
    email           VARCHAR(120) NOT NULL UNIQUE,
    birthday        DATE NOT NULL,
    gender          CHAR(1) NOT NULL CHECK (gender IN ('M', 'F')),
    plan_id         INT REFERENCES plans(plan_id) ON DELETE SET NULL,
    plan_expiry     DATE,
    wallet_balance  NUMERIC(10, 1) NOT NULL DEFAULT 0.0 CHECK (wallet_balance >= 0),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 5. Linked Payment Cards
CREATE TABLE payment_cards (
    card_id         SERIAL PRIMARY KEY,
    member_id       INT NOT NULL REFERENCES members(member_id) ON DELETE CASCADE,
    network         VARCHAR(20) NOT NULL CHECK (network IN ('VISA', 'MASTERCARD')),
    last_4_digits   CHAR(4) NOT NULL,
    expiry_date     CHAR(5) NOT NULL,
    available_funds NUMERIC(10, 1) NOT NULL DEFAULT 0.0 CHECK (available_funds >= 0)
);

-- 6. Bookings
CREATE TABLE bookings (
    booking_id      SERIAL PRIMARY KEY,
    member_id       INT NOT NULL REFERENCES members(member_id) ON DELETE CASCADE,
    space_id        INT NOT NULL REFERENCES spaces(space_id) ON DELETE CASCADE,
    booking_date    DATE NOT NULL,
    start_time      TIME NOT NULL,
    end_time        TIME NOT NULL,
    total_cost      NUMERIC(10, 1) NOT NULL CHECK (total_cost >= 0),
    penalty_applied BOOLEAN NOT NULL DEFAULT FALSE,
    payment_method  VARCHAR(40) NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED'
                    CHECK (status IN ('CONFIRMED', 'COMPLETED', 'CANCELLED')),
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (end_time > start_time)
);

-- Performance Indexes
CREATE INDEX idx_bookings_space_date ON bookings (space_id, booking_date);
CREATE INDEX idx_bookings_member_date ON bookings (member_id, booking_date);
CREATE INDEX idx_spaces_building_floor ON spaces (building_id, floor_number);

-- Seed Data
INSERT INTO plans (plan_name, monthly_fee, description) VALUES
    ('Starter', 30, 'Best for students - Access to standard desks and room bookings'),
    ('Growth',  65, 'Best for daily work - 5 meeting room hours per month and access to 4K monitors'),
    ('Enterprise', 100, 'Best for developers - 15 meeting room hours per month and priority booking');

INSERT INTO buildings (address, district) VALUES
    ('142 Chuy Ave', 'Central Business District · Bishkek'),
    ('88 Manas Ave', 'University & Tech Quarter · Bishkek');

INSERT INTO spaces (building_id, floor_number, room_number, space_type, hourly_rate, features) VALUES
    (1, 1, 'Desk 101', 'DESK', 5,  '1 Gbps Fiber Wi-Fi, Office Chair, Unlimited Coffee, Near Restroom'),
    (1, 2, 'Room 202', 'ROOM', 12, '1 Gbps Fiber Wi-Fi, Ergonomic Chair, Unlimited Coffee, 27" 4K Monitor, Glass Whiteboard'),
    (1, 3, 'Room 304', 'ROOM', 15, '1 Gbps Fiber Wi-Fi, Ergonomic Chair, 4K Smart Display, Laser 4K Projector'),
    (2, 1, 'Desk 105', 'DESK', 7,  '1 Gbps Fiber Wi-Fi, Office Chair, Unlimited Coffee, Glass Whiteboard'),
    (2, 2, 'Room 208', 'ROOM', 10, '1 Gbps Fiber Wi-Fi, Ergonomic Chair, 27" 4K Monitor, Glass Whiteboard'),
    (2, 3, 'Room 301', 'ROOM', 15, '1 Gbps Fiber Wi-Fi, Ergonomic Chair, 4K Smart Display, Acoustic Soundproofing');

-- Sample Dataset: 10 Members (MCU Actors)
INSERT INTO members (first_name, last_name, email, birthday, gender, plan_id, plan_expiry, wallet_balance) VALUES
    ('Robert',    'Downey',      'rdj@gmail.com',            '1965-04-04', 'M', 3, '2027-02-14', 210),
    ('Scarlett',  'Johansson',   'scarlett.j@mail.ru',       '1984-11-22', 'F', 2, '2027-01-13', 85),
    ('Chris',     'Evans',       'chris.evans@gmail.com',    '1981-06-13', 'M', 1, '2027-01-20', 25),
    ('Elizabeth', 'Olsen',       'lizzie.olsen@gmail.com',   '1989-02-16', 'F', 3, '2027-02-01', 150),
    ('Tom',       'Holland',     'tom.holland@gmail.com',    '1996-06-01', 'M', 1, '2027-01-15', 15),
    ('Benedict',  'Cumberbatch', 'b.cumberbatch@gmail.com',  '1976-07-19', 'M', 2, '2027-01-18', 10),
    ('Florence',  'Pugh',        'florence.p@mail.ru',       '1996-01-03', 'F', 2, '2027-01-28', 40),
    ('Chris',     'Hemsworth',   'c.hemsworth@gmail.com',    '1983-08-11', 'M', 3, '2027-02-10', 120),
    ('Vanessa',   'Kirby',       'vanessa.kirby@gmail.com',  '1988-04-18', 'F', 1, '2027-01-25', 50),
    ('Mark',      'Ruffalo',     'mark.ruffalo@gmail.com',   '1967-11-22', 'M', 2, '2027-02-05', 60);

-- Sample Dataset: 8 Linked Payment Cards (members 6 & 9 have none for LEFT JOIN demo)
INSERT INTO payment_cards (member_id, network, last_4_digits, expiry_date, available_funds) VALUES
    (1,  'VISA',       '4242', '09/28', 1500),
    (2,  'MASTERCARD', '5510', '11/27', 420),
    (3,  'VISA',       '1188', '04/28', 180),
    (4,  'MASTERCARD', '9021', '07/29', 950),
    (5,  'VISA',       '3344', '12/26', 75),
    (7,  'MASTERCARD', '6677', '03/28', 310),
    (8,  'VISA',       '8899', '08/29', 800),
    (10, 'MASTERCARD', '2468', '05/28', 260);

-- Sample Dataset: 14 Bookings across both branches, all floors & statuses
INSERT INTO bookings (member_id, space_id, booking_date, start_time, end_time, total_cost, penalty_applied, payment_method, status) VALUES
    (1,  3, '2026-12-14', '09:00', '12:00', 42.8,  FALSE, 'VISA •••• 4242',       'COMPLETED'),
    (2,  2, '2026-12-14', '13:00', '15:00', 24.0,  FALSE, 'MASTERCARD •••• 5510', 'COMPLETED'),
    (3,  1, '2026-12-15', '10:00', '12:00', 10.0,  FALSE, 'WALLET BALANCE',       'CONFIRMED'),
    (4,  6, '2026-12-15', '14:00', '16:00', 30.0,  FALSE, 'MASTERCARD •••• 9021', 'CONFIRMED'),
    (5,  4, '2026-12-16', '09:00', '10:00', 7.0,   FALSE, 'CASH AT RECEPTION',    'CONFIRMED'),
    (6,  5, '2026-12-16', '11:00', '13:00', 14.0,  TRUE,  'CASH AT RECEPTION',    'COMPLETED'),
    (7,  2, '2026-12-17', '17:00', '20:00', 34.2,  FALSE, 'MASTERCARD •••• 6677', 'CONFIRMED'),
    (8,  3, '2026-12-17', '10:00', '11:00', 10.5,  TRUE,  'VISA •••• 8899',       'COMPLETED'),
    (9,  1, '2026-12-18', '13:00', '14:00', 5.0,   FALSE, 'CASH AT RECEPTION',    'CANCELLED'),
    (10, 5, '2026-12-18', '17:00', '19:00', 20.0,  FALSE, 'MASTERCARD •••• 2468', 'CONFIRMED'),
    (1,  6, '2026-12-19', '09:00', '13:00', 57.0,  FALSE, 'VISA •••• 4242',       'CONFIRMED'),
    (2,  4, '2026-12-19', '14:00', '16:00', 14.0,  FALSE, 'WALLET BALANCE',       'CONFIRMED'),
    (4,  2, '2026-12-20', '10:00', '12:00', 24.0,  FALSE, 'MASTERCARD •••• 9021', 'CANCELLED'),
    (8,  6, '2026-12-20', '17:00', '21:00', 57.0,  FALSE, 'VISA •••• 8899',       'CONFIRMED');

-- SQL Injection Defense (Prepared Statement)
PREPARE safe_member_login (VARCHAR) AS
    SELECT member_id, first_name, last_name, email FROM members
    WHERE email = $1;
EXECUTE safe_member_login(''' OR ''1''=''1');
DEALLOCATE safe_member_login;

/* -- Demo Queries

-- 1. View all members
SELECT * FROM members;

-- 2. Find members with a wallet balance greater than $20
SELECT first_name, last_name, email, wallet_balance FROM members
WHERE wallet_balance > 20
ORDER BY wallet_balance DESC;

-- 3. List all rooms sorted by hourly rate
SELECT room_number, floor_number, hourly_rate, features FROM spaces
WHERE space_type = 'ROOM'
ORDER BY hourly_rate ASC;

-- 4. Rooms priced between $10 and $15 per hour
SELECT room_number, space_type, hourly_rate FROM spaces
WHERE hourly_rate BETWEEN 10 AND 15;

-- 5. Members whose email ends with @gmail.com
SELECT first_name, last_name, email FROM members
WHERE email LIKE '%@gmail.com';

-- 6. Members with their active subscription plan name and monthly fee
SELECT members.first_name, members.last_name, plans.plan_name, plans.monthly_fee FROM members
INNER JOIN plans ON members.plan_id = plans.plan_id
ORDER BY plans.monthly_fee DESC;

-- 7. Members without a linked payment method
SELECT members.member_id, members.first_name, members.last_name, members.email FROM members
LEFT JOIN payment_cards ON members.member_id = payment_cards.member_id
WHERE payment_cards.card_id IS NULL;

-- 8. Total number of members on each plan
SELECT plans.plan_name, COUNT(members.member_id) AS member_count FROM plans
LEFT JOIN members ON plans.plan_id = members.plan_id
GROUP BY plans.plan_name
ORDER BY member_count DESC;

-- 9. Members who have spent more than the average booking cost
SELECT first_name, last_name, email FROM members
WHERE member_id IN (
    SELECT member_id FROM bookings
    WHERE total_cost > (SELECT AVG(total_cost) FROM bookings)
); */

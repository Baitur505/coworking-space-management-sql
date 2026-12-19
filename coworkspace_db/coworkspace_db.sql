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

-- 3. Rooms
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

-- 4. Members
CREATE TABLE members (
    member_id       SERIAL PRIMARY KEY,
    first_name      VARCHAR(60) NOT NULL,
    last_name       VARCHAR(60) NOT NULL,
    email           VARCHAR(120) NOT NULL UNIQUE,
    password_hash   TEXT NOT NULL,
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

-- Seed data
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

-- SQL Injection Defense
PREPARE safe_member_login (VARCHAR) AS
    SELECT member_id, first_name, last_name, email
    FROM members
    WHERE email = $1;
EXECUTE safe_member_login(''' OR ''1''=''1');
DEALLOCATE safe_member_login;
# Coworking Space Management System

The project itself is a coworking space management system designed for two non-existent branches (`142 Chuy Ave` and `88 Manas Ave`) located in Bishkek, Kyrgyzstan (though the used currency is USD). It combines a normalized **PostgreSQL** database with a **HTML/CSS/JS** web application where users can log in or sign up, link a payment card, select a membership plan, and book rooms across several floors of the already mentioned fictional building addresses

[Click here to open the web application](https://baitur505.github.io/coworking-space-management-sql/)

The project was done by Baitur Boobekov (SFW-13122) as a part of Database (COM213) course taught at AUCA

---

# Oracle University Learning Certificate

As a requirement of this course, I had to complete at least 19 hours of database-related courses at Oracle MyLearn website by December 26th. I have attached a pdf-file below that confirms that I successfully completed all of the requirements by the specific date
[![Progress & History Report](oracle_certifications/progress_n_history.png)](oracle_certifications/progress_n_history.pdf)

---

## Tools & Technologies Used

* **Database:** PostgreSQL (`coworkspace_db.sql`)
* **Database Management & ERD:** pgAdmin4
* **Frontend:** HTML, CSS, JS (`index.html`)
* **Typography:** Google Fonts (`Plus Jakarta Sans` and `JetBrains Mono`)

---

## Features

### Web Application ([Demo](https://baitur505.github.io/coworking-space-management-sql/))
* **Authentication & Verification:**
  * `Log In` / `Sign Up` screen first, with automatic reset to Log In after logging out
  * Strict name validation
  * `MM/DD/YYYY` birthday formatting
  * Default password strength meter
  * Cloudflare anti-bot verification check
  * 6-digit e-mail one-time code 2-step verification
  
* **Membership Plans & Access Control:**
  * **Starter ($30/mo):** Best for students — access to standard desks and room bookings. Third floor rooms are unavailable for this plan
  * **Growth ($65/mo):** Best for daily work — 5 meeting room hours per month and access to 4K monitors
  * **Enterprise ($100/mo):** Best for developers — 15 meeting room hours per month, assigned personal locker, and priority booking.
  * Includes a **confirmation message** before switching active plans
  
* **Payments & Profile Menu:**
  * Card linking with `VISA` / `MASTERCARD` detection
  * 16-digit validation
  * `MM/YY` expiry
  * 3-digit `CVV`
  * Available funds check
  * Wallet balance top-up, cash at reception option, and single-decimal dollar formatting
  
* **Profile Menu:**
  * Ability to upload your own profile picture in PNG/JPEG format
  * Personal details
  * Active plan status and its expiry date
  * Balance summary
  
* **Interactive Multi-Week Schedule:**
  * Two separate branches (`142 Chuy Ave` & `88 Manas Ave`) with rooms on three different floors (`Floor 1 - 3`)
  * Room feature popovers and a side-by-side comparison option
  * One hour intervals between bookings
  * `5%` automatic discount** for bookings of 3+ hours straight
  * `70%` of the cost late penalty for being late for 15 minutes or more
  * 14 days in advance booking limit
  * 21 hours per week limit
  * Automated prevention of overlap booking amongst users
  * Operating hours: **From 9AM to 9PM** daily (closed **from 4PM to 5PM** for cleaning)

* **Other Features:**
  * `My Bookings` table with a summary of all actions
  * `Rules` page
  * `Dark` / `Light` theme toggle

# Database

### PostgreSQL Database ([`coworkspace_db.sql`](coworkspace_db/coworkspace_db.sql))
* **6 Normalized Tables:**
  `plans`, `buildings`, `spaces`, `members`, `payment_cards`, and `bookings` with
  `PRIMARY KEY`, `FOREIGN KEY` (`ON DELETE CASCADE`), `UNIQUE`, and `CHECK` constraints
  
```sql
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
```
* **Performance Indexes:** `idx_bookings_space_date`, `idx_bookings_member_date`, and `idx_spaces_building_floor`
```sql
-- Performance Indexes
CREATE INDEX idx_bookings_space_date ON bookings (space_id, booking_date);
CREATE INDEX idx_bookings_member_date ON bookings (member_id, booking_date);
CREATE INDEX idx_spaces_building_floor ON spaces (building_id, floor_number);
```

* **Seed Data:** Pre-loaded plans, Bishkek buildings, and Floor 1–3 rooms/desks (no fake member accounts)
```sql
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
 ```

### ER Diagram

![CoworkSpace ER Diagram](er_diagram/coworkspace_db_erd.png)

### SQL Injection Defense
The login query is protected from SQL injection using a prepared statement that reads the user's input as plain text rather than a command

```sql
PREPARE safe_member_login (VARCHAR) AS
    SELECT member_id, first_name, last_name, email
    FROM members
    WHERE email = $1;
EXECUTE safe_member_login(''' OR ''1''=''1');
DEALLOCATE safe_member_login;
```

1. **`PREPARE`:** PostgreSQL parses and compiles the SQL query template before any user input is introduced. The `$1` placeholder strictly tells the database to expect a single data value—never executable SQL code
2. **`EXECUTE`:** When a malicious payload like `' OR '1'='1` is passed into `$1`, PostgreSQL treats the entire string as a literal email address to search for. Because it cannot alter the logic of query, the attack is completely neutralized
3. **`DEALLOCATE`:** Releases the prepared statement from the database session memory once the query is finished

---

## Project Files

| File | Description |
| :--- | :--- |
| `index.html`) | Web application |
| `coworkspace_db.sql` | PostgreSQL schema, seed data, performance indexes, and SQL injection defense script |
| `coworkspace_db_erd.png` | ER diagram |
| `README.md` | Project overview, tools, and features |

---

## How to run it?

1. **Web Application:** [Click here to open the web application](https://baitur505.github.io/coworking-space-management-sql/)

2. **Database:**
   * Open pgAdmin4
   * Create a new database named **`coworkspace_db`**
   * Open **Query Tool**, paste `coworkspace_db.sql`, and execute the script
   * Right-click **`coworkspace_db`** in the list of databases on your computer, choose **ERD For Database** to view the ER diagram

# CoworkSpace — Coworking Space Management System

**CoworkSpace** is a coworking space management system designed for two non-existent branches (`142 Chuy Ave` and `88 Manas Ave`) located in Bishkek, Kyrgyzstan (though the currency used is USD). It combines a normalized **PostgreSQL** database with a standalone **HTML/CSS/JavaScript** web app where users can log in or sign up, link a payment card, select a membership plan, and book rooms across several floors of the already mentioned building addresses

*The link to the web application:* https://baitur505.github.io/coworking-space-management-sql/

---

## Tools & Technologies Used

* **Database:** PostgreSQL (`coworkspace_db.sql`)
* **Database Management & ERD:** pgAdmin4
* **Frontend:** HTML5, CSS3, Vanilla JavaScript (`index.html`)
* **Typography:** Google Fonts (`Plus Jakarta Sans` and `JetBrains Mono`)

---

## Features

### Web Application (`index.html`)
* **Authentication & Verification:**
  * Log In / Sign Up screen first, with automatic reset to Log In after logging out
  * Strict name validation (letters only)
  * `MM/DD/YYYY` birthday formatting
  * Default password strength meter
  * Cloudflare anti-bot verification check
  * 6-digit Gmail One-time code 2-step verification
  
* **Membership Plans & Access Control:**
  * **Starter ($30.0/mo):** Best for students — access to standard desks and room bookings. Third floor rooms are unavailable for this plan
  * **Growth ($65.0/mo):** Best for daily work — 5 meeting room hours per month and access to 4K monitors
  * **Enterprise ($100.0/mo):** Best for developers — 15 meeting room hours per month, assigned personal locker, and priority booking.
  * Includes a **confirmation message** before switching active plans
  
* **Payments & Profile Menu:**
  * Card linking with `VISA` / `MASTERCARD` detection
  * 16-digit validation
  * `MM/YY` expiry
  * 3-digit CVV
  * Available funds check.
  * Wallet balance top-up, cash at reception option, and single-decimal dollar formatting
  
* **Profile Menu:**
  * Top-right profile dropdown with JPEG/PNG avatar upload
  * Personal details
  * Active plan status and expiry date
  * Balance summary.
  
* **Interactive Multi-Week Schedule:**
  * Two separate branches (**142 Chuy Ave** & **88 Manas Ave**) with rooms on three different floors (Floor 1 - 3)
  * Room feature popovers and a side-by-side comparison option
  * 1-hour intervals between reserving rooms
  * 5% automatic discount** for bookings of 3+ hours straight
  * 70% of the cost late penalty for being late for more than 15 minutes
  * 14-day advance booking limit
  * 21 hours/week cap
  * Automated prevention of overlap booking
  * Operating hours: **9:00 AM – 9:00 PM** daily (closed **4:00 PM – 5:00 PM** for cleaning)

* **Other:**
  * **My Bookings** table with check-in/late-penalty actions and total reservations/spend summary
  * **House Rules** page
  * **Dark / Light theme** toggle

## DATABASE

### PostgreSQL Database (`coworkspace_db.sql`)
* **6 Normalized Tables:** `plans`, `buildings`, `spaces`, `members`, `payment_cards`, and `bookings` with `PRIMARY KEY`, `FOREIGN KEY` (`ON DELETE CASCADE`), `UNIQUE`, and `CHECK` constraints
* **Seed Data:** Pre-loaded plans, Bishkek buildings, and Floor 1–3 rooms/desks (no fake member accounts)
* **Performance Indexes:** `idx_bookings_space_date`, `idx_bookings_member_date`, and `idx_spaces_building_floor`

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
| `index.html` | Complete web application |
| `coworkspace_db.sql` | PostgreSQL schema, seed data, indexes, and SQL injection defense script |
| `coworkspace_db_erd.png` | ER diagram screenshot from pgAdmin4 |
| `README.md` | Project overview, tools, and features |

---

## How to Run

1. **Web App:** Double-click `index.html` to open it in any browser.

2. **Database (pgAdmin4):**
   * Create a new database named **`coworkspace_db`**.
   * Open **Query Tool**, paste `coworkspace_db.sql`, and press **`F5`**.
   * Right-click **`coworkspace_db`** → **ERD For Database** to view the diagram.

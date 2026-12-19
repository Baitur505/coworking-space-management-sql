# CoworkSpace — Coworking Space Management System

**CoworkSpace** is a database-driven coworking reservation and management system built with **PostgreSQL** and a standalone **HTML/CSS/JavaScript** web interface. It models real-world workspace operations across two Bishkek branches (`142 Chuy Ave` and `88 Manas Ave`), allowing members to register, choose a membership plan, link a payment card, and reserve desks or rooms on an interactive multi-week schedule.

---

## Tools & Technologies Used

* **Database:** PostgreSQL (`coworkspace_db.sql`)
* **Database Management & ERD:** pgAdmin 4 (Query Tool & ERD For Database)
* **Frontend:** HTML5, CSS3, Vanilla JavaScript (single-file `index.html` — no build tools required)
* **Typography:** Google Fonts (`Plus Jakarta Sans`, `JetBrains Mono`)
* **Version Control & Hosting:** GitHub & GitHub Pages (optional live web preview)

---

## Features

### Web Application (`index.html`)
* **Authentication & Verification:**
  * Log In / Sign Up screen first, with automatic reset to Log In on logout.
  * Strict name validation (letters only), `MM/DD/YYYY` birthday formatting, password strength meter, Cloudflare-style verification check, and 6-digit Gmail OTP verification.
* **Membership Plans & Access Control:**
  * **Starter ($30.0/mo):** Best for students — access to standard desks and room bookings. **Floor 3 rooms are locked in grey as Unavailable** with a popup prompt to switch plans.
  * **Growth ($65.0/mo):** Best for daily work — 5 meeting room hours per month and access to 4K monitors.
  * **Enterprise ($100.0/mo):** Best for developers — 15 meeting room hours per month, assigned personal locker, and priority booking.
  * Includes a **confirmation modal** before switching active plans.
* **Payments & Profile Menu:**
  * Card linking with `VISA` / `MASTERCARD` detection, 16-digit validation, `MM/YY` expiry, 3-digit CVV, and available funds check.
  * Wallet balance top-up, cash at reception option, and `n.0` single-decimal dollar formatting across the UI.
  * Top-right profile dropdown with JPEG/PNG avatar upload, locked personal details, active plan status, and balance summary.
* **Interactive Multi-Week Schedule:**
  * Two separate branches (**142 Chuy Ave** & **88 Manas Ave**), Floors 1–3, with room feature popovers and a side-by-side comparison modal.
  * **1-hour intervals**, **5% automatic discount** for bookings of 3+ hours straight, **70% late penalty** (>15 min late), **14-day advance booking limit**, **21 hours/week cap**, and cross-building overlap prevention.
  * Operating hours: **9:00 AM – 9:00 PM** daily (closed **4:00 PM – 5:00 PM** for cleaning).
* **Booking History, House Rules & Theme:**
  * **My Bookings** table with check-in/late-penalty actions and total reservations/spend summary.
  * Numbered **House Rules** page.
  * Smooth split-screen curtain **Dark / Light theme** toggle.

### PostgreSQL Database (`coworkspace_db.sql`)
* **6 Normalized Tables:** `plans`, `buildings`, `spaces`, `members`, `payment_cards`, and `bookings` with `PRIMARY KEY`, `FOREIGN KEY` (`ON DELETE CASCADE`), `UNIQUE`, and `CHECK` constraints (`0.0` defaults for `wallet_balance` and `available_funds`).
* **Seed Data:** Pre-loaded plans, Bishkek buildings, and Floor 1–3 rooms/desks (no fake member accounts).
* **Performance Indexes:** `idx_bookings_space_date`, `idx_bookings_member_date`, and `idx_spaces_building_floor`.
* **SQL Injection Defense (3 Methods):**
  1. **Prepared Statement** (`PREPARE ... EXECUTE ($1)`)
  2. **Stored Function** (`get_member_by_email`)
  3. **Principle of Least Privilege** (`cowork_app_user` role with `DROP`, `TRUNCATE`, and `DELETE` revoked)

---

## Project Files

| File | Description |
| :--- | :--- |
| `index.html` | Complete standalone web application |
| `coworkspace_db.sql` | PostgreSQL schema, seed data, indexes, and SQLi defense scripts |
| `coworkspace_db_erd.png` | ER diagram screenshot exported from pgAdmin 4 |
| `README.md` | Project overview, tools, and features |

---

## How to Run

1. **Web App:** Double-click `index.html` to open it in any browser.
2. **Database (pgAdmin 4):**
   * Create a new database named **`coworkspace_db`**.
   * Open **Query Tool**, paste `coworkspace_db.sql`, and press **`F5`**.
   * Right-click **`coworkspace_db`** → **ERD For Database** to view the diagram.

---

## Support & Contact

* **Locations:** 142 Chuy Ave (Floors 1–3) · 88 Manas Ave (Floors 1–3)
* **Phone:** `+996 508 01 00 08`
* **Email:** `bb13122@auca.kg`
# The database

How the backend stores its data, what is in it, and how to open it and run your own queries.

## Contents

1. [How it works](#how-it-works)
2. [The tables](#the-tables)
3. [Open it in an app (like Sequel Pro)](#open-it-in-an-app-like-sequel-pro)
4. [Query it from the terminal](#query-it-from-the-terminal)
5. [Useful queries](#useful-queries)
6. [Before you edit by hand](#before-you-edit-by-hand)
7. [Reset the data](#reset-the-data)
8. [Switch to MySQL](#switch-to-mysql)

## How it works

The database is **one ordinary file**: `backend/database/database.sqlite`. There is no database server to install or start.

| | MySQL | SQLite (used here) |
| --- | --- | --- |
| What runs | A separate server program | Nothing: just a file |
| How Laravel connects | Over a port, with a username and password | Opens the file directly on each request |
| How you inspect it | Sequel Pro / TablePlus connects to the server | A SQLite app or `sqlite3` opens the file |

The whole database (tables, indexes, rows) lives in that one file, and PHP's SQLite driver reads and writes it directly. It's the same idea as `sqflite` in Flutter: the app opens a `.db` file on the device.

- **How Laravel finds it:** `backend/.env` has `DB_CONNECTION=sqlite` and no `DB_DATABASE` line, so Laravel uses its default, `database/database.sqlite`. `php artisan serve`, `migrate` and `tinker` all use that file.
- **It is not in git** (`backend/database/.gitignore`), so your local data is never committed. `composer setup` creates it.
- **Tests never touch it:** PHPUnit uses an in-memory database, and the automated full-app test (`scripts/test.sh e2e`) uses its own `database/e2e.sqlite`, which it deletes afterwards.
- **Why SQLite:** nothing to install, so anyone can clone the project and run it in one step. It is right for one admin on a laptop. A real server with many users would use MySQL or PostgreSQL ([switch below](#switch-to-mysql): only `.env` changes).

## The tables

```text
users                              employees
─────────────────────              ─────────────────────────────
id            PK                   id             PK
name                               user_id        FK → users.id (unique, delete cascades)
email         unique               employee_code  unique, e.g. EMP-0001
password      bcrypt hash, or NULL designation
role          admin | employee     department     indexed
created_at / updated_at            joining_date   date
                                   is_active      1 or 0
                                   created_at / updated_at

personal_access_tokens: one row per signed-in device (Sanctum), the token stored as a hash, with expires_at
migrations:             which migration files have run
```

- An **employee** always has a **user** (name and email live there). Their `password` is `NULL`, so they can't sign in.
- The **admin** is a user with no employee row.
- Deleting a user deletes their employee (`on delete cascade`).
- `years_of_service` and `is_highlighted` are **not columns**: the API works them out for today on every request.

## Open it in an app (like Sequel Pro)

Sequel Pro only works with MySQL, so it can't open SQLite. These do, and feel the same:

| App | Price | How to open |
| --- | --- | --- |
| **TablePlus** | Free tier is enough | New connection → **SQLite** → pick `backend/database/database.sqlite` |
| **DB Browser for SQLite** | Free, open source | **Open Database** → pick the file |
| **DBeaver** | Free | New connection → SQLite → pick the file |
| **VS Code** | Free | Install a SQLite viewer extension, then open the file |

In any of them you get the tables, the rows and a SQL query tab.

## Query it from the terminal

macOS already includes `sqlite3`.

**A quick read-only query** (`-readonly` guarantees nothing changes):

```bash
cd backend
sqlite3 -readonly -header -column database/database.sqlite \
  "SELECT u.name, u.role, e.employee_code, e.joining_date, e.is_active
   FROM users u LEFT JOIN employees e ON e.user_id = u.id LIMIT 5;"
```

```text
name           role      employee_code  joining_date         is_active
-------------  --------  -------------  -------------------  ---------
Admin          admin
Asha Rao       employee  EMP-0001       2019-08-10 00:00:00  1
Rahul Menon    employee  EMP-0002       2021-12-10 00:00:00  1
```

**An interactive SQL prompt** on whatever database `.env` points at (also in VS Code: **Run and Debug → backend (database shell)**):

```bash
cd backend
php artisan db
```

Inside it:

| Type | Does |
| --- | --- |
| `.tables` | Lists the tables |
| `.schema employees` | Shows how a table was created |
| `.headers on` then `.mode column` | Shows results as a neat table with headings |
| `SELECT … ;` | Runs a query. **End SQL with `;`**. If you see `...>`, it's waiting for the `;` |
| `.quit` (or Ctrl+D) | Leaves |

**Other ways in:**

```bash
php artisan db:show          # the connection, the tables and their sizes
php artisan db:table users   # one table's columns and indexes
php artisan tinker           # query through the models instead of SQL
```

In `tinker`, for example:

```php
App\Modules\Employee\Models\Employee::with('user')->first();
App\Modules\Auth\Models\User::where('role', 'admin')->get();
```

## Useful queries

Everyone with their employee record:

```sql
SELECT u.name, u.email, e.employee_code, e.department, e.joining_date, e.is_active
FROM employees e JOIN users u ON u.id = e.user_id
ORDER BY u.name;
```

How many people in each department:

```sql
SELECT department, COUNT(*) AS people FROM employees GROUP BY department ORDER BY people DESC;
```

Who is signed in, and until when:

```sql
SELECT name AS device, tokenable_id AS user_id, last_used_at, expires_at FROM personal_access_tokens;
```

## Before you edit by hand

- **Reading is always safe.** Use `-readonly`, or only run `SELECT`.
- **Hand edits skip the API's validation.** You could save an employee with no user, a bad date or a duplicate email: data the API would never have accepted, and that may confuse the app. Prefer changing data through the app.
- **Save or discard edits in the GUI straight away.** SQLite lets only one writer use the file at a time, so a change left unsaved in a GUI app can block the API from saving.
- **Passwords are bcrypt hashes**, so you'll see `$2y$12$…`, never `password`. That's expected and can't be reversed.
- **Back up first** if the data matters: `cp database/database.sqlite database/backup.sqlite` (any `*.sqlite` file in that folder stays out of git).

## Reset the data

```bash
cd backend
php artisan migrate:fresh --seed
```

This **deletes every table and row**, creates them again and loads the demo admin and 20 employees, with dates relative to today. Also in VS Code: **Run and Debug → backend (reset demo data)**. Never run it on a real server.

## Switch to MySQL

1. Create an empty database, e.g. `employee_management`.
2. In `backend/.env`:

   ```dotenv
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=employee_management
   DB_USERNAME=root
   DB_PASSWORD=
   ```

3. `php artisan migrate:fresh --seed`

No code changes: the migrations and queries work on both. Then open it in Sequel Pro or TablePlus as usual.

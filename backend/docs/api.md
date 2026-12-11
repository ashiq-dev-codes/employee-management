# API reference

Every endpoint of the backend, with what to send and what comes back. The contract these follow is [spec §4](../../docs/spec.md#4-api); this page is the practical version.

- **Base URL:** `http://127.0.0.1:8000/api` (when running `composer dev`)
- **Format:** JSON. Send `Accept: application/json` on every request.
- **Sign-in:** every route except `POST /auth/login` needs `Authorization: Bearer <token>` from an **admin**.

## Endpoints at a glance

| Method | Path | What it does | Success |
| --- | --- | --- | --- |
| `POST` | `/auth/login` | Sign in, get a token | `200` |
| `GET` | `/auth/me` | Who am I? (the app's start-up check) | `200` |
| `POST` | `/auth/logout` | Sign out: deletes this token | `200` |
| `GET` | `/employees` | Every employee, sorted by name | `200` |
| `GET` | `/employees/{id}` | One employee | `200` |
| `POST` | `/employees` | Add an employee (and their user) | `201` |
| `PUT` | `/employees/{id}` | Edit an employee | `200` |
| `DELETE` | `/employees/{id}` | Delete an employee and their user | `200` |
| `GET` | `/up` (no `/api`) | Health check | `200` |

## The response shape

Every answer, success or error, has the same three keys:

```json
{ "status": true,  "message": "Employees retrieved successfully.", "data": [ ... ] }
{ "status": false, "message": "Employee not found.",               "data": null }
```

- `status`: `true` for success, `false` for an error. The HTTP status code says the same thing and is the source of truth.
- `message`: a sentence the app can show as it is.
- `data`: the result, or `null`.
- A validation error (`422`) adds `errors`, one list of messages per field:

```json
{
  "status": false,
  "message": "This email is already in use.",
  "data": null,
  "errors": { "email": ["This email is already in use."] }
}
```

## Errors

| Status | When | `message` |
| --- | --- | --- |
| `401` | No token, or an unknown, revoked or expired one | "Unauthenticated." |
| `403` | A valid token, but not an admin | "Only admins can use this app." |
| `404` | Unknown employee id, or unknown URL | "Employee not found." / "Not Found." |
| `405` | Wrong method for the URL (an `Allow` header lists the right ones) | "Method Not Allowed." |
| `422` | Invalid input (see [Validation](#validation)) | the first error, plus `errors` |
| `429` | Too many requests (see [Rate limits](#rate-limits)); `Retry-After` says how many seconds to wait | "Too Many Attempts." |
| `500` | Anything unexpected | "Something went wrong on our side. Please try again." (no internal details unless `APP_DEBUG=true`) |

## Sign-in

### `POST /auth/login`

```bash
curl -X POST http://127.0.0.1:8000/api/auth/login -H 'Accept: application/json' \
  -d email=admin@example.com -d password=password -d device_name=Terminal
```

| Field | Required | Notes |
| --- | --- | --- |
| `email` | yes | Trimmed and lower-cased first |
| `password` | yes | |
| `device_name` | no | Names the token (the app sends the platform, e.g. "macOS"); default `app` |

`200`, "Signed in successfully.":

```json
{
  "token": "1|q8V…",
  "token_type": "Bearer",
  "expires_at": "2026-12-18T10:00:00+00:00",
  "user": { "id": 1, "name": "Admin", "email": "admin@example.com", "role": "admin" }
}
```

- The token lasts **7 days**. Send it as `Authorization: Bearer 1|q8V…`.
- Unknown email **or** wrong password → `422`, `errors.email: ["These credentials do not match our records."]`. The answer is the same for both, so nobody can find out which emails have accounts.
- An employee's account (even with a password) → `403` "Only admins can use this app."
- **5 attempts a minute** per email and IP address, then `429`.

### `GET /auth/me`

`200`, "User retrieved successfully.", `data`: `{"id", "name", "email", "role"}`. The app calls this on start-up to check that the saved token still works.

### `POST /auth/logout`

Deletes the token used for this request. `200`, "Signed out successfully.", `data: null`. Using that token again gives `401`.

## Employees

### One employee

Every employee endpoint returns employees in this shape:

```json
{
  "id": 1,
  "employee_code": "EMP-0001",
  "name": "Asha Rao",
  "email": "asha.rao@example.com",
  "designation": "Engineering Manager",
  "department": "Engineering",
  "joining_date": "2019-08-10",
  "is_active": true,
  "years_of_service": 7,
  "is_highlighted": true
}
```

| Key | Meaning |
| --- | --- |
| `employee_code` | `EMP-` and the id with 4 digits. Made by the server, never editable |
| `name`, `email` | Stored on the employee's **user** |
| `joining_date` | `YYYY-MM-DD`; may be in the future (someone starting next month) |
| `years_of_service` | Whole completed years, worked out for today; `0` before the joining date |
| `is_highlighted` | `true` when active **and** joined more than 5 years ago. Worked out for today on every request; the app shows it as is |

### `GET /employees`

`200`, "Employees retrieved successfully.", `data`: every employee, sorted by name.

### `GET /employees/{id}`

`200`, "Employee retrieved successfully.", `data`: one employee. Unknown id → `404` "Employee not found.".

### `POST /employees`

```bash
curl -X POST http://127.0.0.1:8000/api/employees \
  -H "Authorization: Bearer $TOKEN" -H 'Accept: application/json' -H 'Content-Type: application/json' \
  -d '{"name":"Lina Haddad","email":"lina.haddad@example.com","designation":"Product Designer",
       "department":"Product","joining_date":"2026-12-10","is_active":true}'
```

Creates the user (role `employee`, no password) and the employee together, in one transaction: both are saved, or neither. `201`, "Employee added successfully.", `data`: the new employee, with its code and highlight.

### `PUT /employees/{id}`

The same six fields as `POST`. `200`, "Employee updated successfully.", `data`: the employee as it is now (its highlight may have changed). Unknown id → `404`. Keeping the employee's own email is allowed; taking another user's is not.

### `DELETE /employees/{id}`

Deletes the employee **and their user**. `200`, "Employee deleted successfully.", `data: null`. Unknown id → `404`.

## Validation

For `POST` and `PUT /employees`. Text is trimmed and the email lower-cased before checking. Other fields in the body are ignored.

| Field | Rule | Message |
| --- | --- | --- |
| `name` | required, 2–100 characters | "Enter a name." / "The name must be between 2 and 100 characters." |
| `email` | required, valid, max 255, not used by any other user | "Enter an email address." / "Enter a valid email address." / "This email is already in use." |
| `designation` | required, max 100 | "Enter a designation." |
| `department` | required, max 100 | "Enter a department." |
| `joining_date` | required, `YYYY-MM-DD`, from 1 Jan 1950 to one year from today | "Enter a joining date." / "Enter a date between 1 Jan 1950 and one year from today." |
| `is_active` | required, `true` or `false` | "Choose whether the employee is active." |

## Rate limits

| Routes | Limit | Counted per |
| --- | --- | --- |
| `/employees…` (reads and writes together) | 60 a minute | signed-in user |
| `POST /auth/login` | 5 a minute | email + IP address |

Going over gives `429` with `Retry-After`; the count starts again after a minute. The limits are constants in each module's service provider.

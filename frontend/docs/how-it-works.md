# How the app works

What happens, step by step, in each part of the app. Each section names the files involved, so you can follow along in the code.

## Contents

1. [The layers](#the-layers)
2. [Start-up](#start-up)
3. [Signing in](#signing-in)
4. [Loading employees](#loading-employees)
5. [Adding, editing and deleting](#adding-editing-and-deleting)
6. [When something goes wrong](#when-something-goes-wrong)
7. [Signing out and expired sessions](#signing-out-and-expired-sessions)
8. [Layouts, theme and motion](#layouts-theme-and-motion)

## The layers

Every feature works the same way. Data flows one way:

```text
Page / Widget ──▶ Cubit ──▶ Repo ──▶ DataSource ──▶ api (Dio) ──▶ Laravel
   draws the       holds the   one method   one API call,    the one HTTP client:
   state           state,      per action   reads the JSON   base URL, timeouts,
                   catches                                   token interceptor
                   errors
```

| Layer | Job | Example |
| --- | --- | --- |
| **Page / Widget** | Draws the current state; sends taps to the cubit | `EmployeeListPage` |
| **Cubit** | Holds the state (`Loading`, `Success`, `Failure`…); catches errors | `EmployeeListCubit` |
| **Repo** (abstract + impl) | What the feature can do: get, add, update, delete | `EmployeeRepo` |
| **DataSource** (abstract + impl) | One API call per method; turns JSON into models | `EmployeeDataSourceImpl` |
| **Model** | Reads the JSON safely: a missing or wrong value becomes `null`, never a crash | `EmployeeModel` |

Cubits only know the **abstract** repo, so tests can give them a fake one. `get_it` (`injection_container.dart` + each feature's `*_injection.dart`) connects the real ones.

## Start-up

Files: `main.dart`, `app.dart`, `feature/auth/presentation/cubit/auth_cubit.dart`, `page/splash_page.dart`, `shared/utils/storage/app_storage.dart`.

1. `main()` opens `AppStorage` (so the first frame already has the saved theme), reads the saved token from secure storage into `AppConfig.token`, registers every dependency, then shows `App`.
2. `App` shows the **Splash**, which asks `AuthCubit` to **auto-login** (as zero_40 does):
   - **No token** → **Login**.
   - **A token** → `GET /api/auth/me` checks it with the server:
     - `200` → **Home** (the dashboard).
     - `401` (expired or revoked) → `AppInterceptor` forgets the token → **Login**, with "Your session has expired. Please sign in again."
     - **Server unreachable** → the **Splash** stays, with a message and **Retry**. The token is **kept**: being offline doesn't sign you out.
3. Which of Splash, Login or Home is on screen depends only on `AuthCubit`'s state (`_AuthGate` in `app.dart`). No router is needed.

## Signing in

Files: `feature/auth/presentation/page/login_page.dart`, `widget/login_page/login_form.dart`, `cubit/auth_cubit.dart`.

1. The form checks the fields first with corextra's `FormValidators` (empty, bad email) and shows the problem under the field.
2. **Sign in** → `AuthCubit.login()` → `AuthRepo.login()` → `POST /api/auth/login` with a `LogInParam`. The button shows a spinner and the form is locked.
3. The answer:
   - **Success** → `AppInterceptor` keeps the token from the answer, in secure storage **and** in memory (`AppConfig.token`), then `AuthCubit` switches to **Home**.
   - **Wrong email or password (`422`)** → the server's message appears under the email field.
   - **Not an admin (`403`)** → a banner: "Only admins can use this app."
   - **Offline, too many tries…** → a banner with the reason.
4. From now on, `AppInterceptor` adds `Authorization: Bearer <token>` to every request.

## Loading employees

Files: `feature/home/presentation/page/home_page.dart`, `feature/employee/presentation/cubit/`, `page/`.

1. `HomePage` creates the employee cubits **once**, shared by Dashboard and Employees, so switching tabs never reloads.
2. `EmployeeListCubit` calls `GET /api/employees` and shows a shimmering skeleton meanwhile.
3. The list arrives with `years_of_service` and `is_highlighted` already worked out by the server. **The app never works out the 5-year rule itself**: it shows what the API says.
4. The list comes 20 at a time. Search, filter chips and sort are sent to the server (`EmployeeListCubit` keeps the query) and start again at page 1; search waits 350 ms after you stop typing. Pulling up at the end asks for the next page. The Dashboard, stat cards and chip counts come from one `GET employees/summary` (`EmployeeSummaryCubit`), so they always count everyone.
5. **Refresh** (button or pull down) loads again while keeping the current list on screen. The spinner stays at least 0.6 s, so even a fast local answer is seen, then a snackbar says "Employee list updated.". If it fails, the snackbar says why and the list stays.

## Adding, editing and deleting

Files: `feature/employee/presentation/widget/employee_actions.dart`, `widget/employee_form/`, `cubit/employee_form/`.

**Add / edit:**

1. **Add employee** (or **Edit** from a row's ⋮ menu or the details) opens the form: a dialog on wide screens, a full page on phones.
2. Fields are checked on **Save**, then as you type.
3. **Save** → `EmployeeFormCubit` → `POST /api/employees` (add) or `PUT /api/employees/{id}` (edit).
4. The answer:
   - **Success** → the form closes, the list puts in **the employee the server sent back** (with its code and new highlight), and a snackbar confirms it.
   - **`422`** (e.g. "This email is already in use.") → the message appears under the matching field.
   - **Anything else** → a banner above the buttons; the form stays open with your input.
5. Closing a form with changes asks "Discard changes?" first.

**Delete:**

1. **Delete** (row menu or details) asks "Delete Asha Rao?" with a red button.
2. Confirm → `DELETE /api/employees/{id}` → the row is removed and a snackbar confirms it.
3. If it fails, the row stays and a snackbar says why.

## When something goes wrong

Files: `shared/utils/dio/dio_interceptors.dart`, `shared/utils/exception/error_handler.dart`, `shared/widgets/ui_states/`.

`AppInterceptor` gives every failed request a plain message (as zero_40's interceptor does); `ErrorHandler` picks the icon and shows that message:

| Cause | What the user sees |
| --- | --- |
| No connection / server down | "Could not connect to the server. Please check your network." (corextra's `DioErrorHandler`) |
| Too slow | A timeout message (corextra) |
| `422` | The server's message under the right field |
| `429` | Too many requests, with when to try again |
| `500` | "Something went wrong on our side…" |
| A broken response | An error, never a silently empty list |

Full-page errors always offer **Retry**; failures that keep the screen (refresh, delete) use a snackbar.

## Signing out and expired sessions

- **Sign out** (account menu) → `POST /api/auth/logout` → the token is deleted on the server and the device → **Login**. Open dialogs and snackbars are closed. If the server can't be reached, the device still signs out.
- **Expired or revoked token while using the app:** any request answered with `401` (or `403`) makes `AppInterceptor` end the session through `DioExtras.endSession` → **Login** with "Your session has expired. Please sign in again." (or the API's reason). A request that fails late, after a newer sign-in, leaves the new session alone.

## Layouts, theme and motion

- **Layout by width, not by device** (`home_page.dart`): bottom bar under 600 px, icon rail from 600 px, sidebar from 1200 px. A table of employees from 1024 px, two columns of tiles from 768 px, one below. Resizing a desktop window changes the layout live.
- **Theme** (`feature/theme/`): System (follows the device), Light or Dark from the theme button; the choice is saved with `shared_preferences` and restored before the first frame.
- **Motion:** rows fade and rise in, numbers count up, colours animate, every tappable thing ripples. All motion turns off when the device asks to reduce motion.
- **Accessibility:** tap targets at least 48 px, screen-reader labels for every employee, layouts tested at 200% text size, and the highlight never depends on colour alone.

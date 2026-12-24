# Zylu Employee Management

An employee directory built with **Laravel** (API), **Flutter** (app) and **SQLite**.
It lists every employee and highlights in **green** those who are active and have completed
more than five years with the organisation.

## Screenshots

**Desktop**

![Employee directory on desktop](docs/directory.png)

**Mobile**

| All employees | Employee details | Dark theme, filtered |
|:---:|:---:|:---:|
| <img src="docs/mobile-list.png" width="250" alt="Employee list on a phone"> | <img src="docs/mobile-details.png" width="250" alt="Employee details on a phone"> | <img src="docs/mobile-dark.png" width="250" alt="Highlighted employees in the dark theme"> |

## Project layout

- **Specification:** [specs/SPEC.md](specs/SPEC.md)
- **Backend:** [`backend/`](backend)
- **Frontend:** [`frontend/`](frontend) (web, Android, iOS)

## Features

- All employees, with green highlighting for active staff over five years
- Add, edit and delete, with validation messages beside each field
- Search, status and department filters, and sorting
- Organisation-wide counts that double as filters
- Phone and desktop layouts, light and dark themes

## Requirements

- PHP 8.4.1 or newer with the `pdo_sqlite` extension, and Composer
- Flutter 3.50 or newer (Dart 3.14)
- Chrome, or an Android/iOS device or emulator

No database server is needed.

## Run it

**1. API** (first terminal)

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
touch database/database.sqlite
php artisan migrate --seed
php artisan serve
```

The API is now at `http://127.0.0.1:8000/api/employees`, with 18 fictional employees.

**2. App** (second terminal)

```bash
cd frontend
flutter pub get
flutter run -d chrome
```

The Android emulator and iOS simulator find the API automatically. For a physical phone, start
the API with `php artisan serve --host=0.0.0.0` and give the app your computer's address:

```bash
flutter run --dart-define=API_URL=http://192.168.1.10:8000/api
```

## Test it

```bash
cd backend && php artisan test
cd frontend && flutter analyze && flutter test
```

## How the green highlight works

```
highlighted = is_active AND today > (joined_on + 5 years)
```

The rule exists in one place, `Employee::isHighlighted()` in
[`backend/app/Models/Employee.php`](backend/app/Models/Employee.php). The API sends the result
as `is_highlighted`, and the Flutter card only reads it.

"More than 5 years" is treated strictly: on the exact fifth anniversary an employee is not yet
green, and becomes green the next day. The sample data includes both sides of that boundary
(Arjun Reddy and Meera Joshi, on the day you seed) and long-serving inactive employees who stay
uncoloured.

## How a request flows

1. `DirectoryScreen` asks `EmployeeController` (Flutter state) to load.
2. `EmployeeApi` calls `GET /api/employees`.
3. Laravel's `EmployeeController` reads the employees; `EmployeeResource` shapes the JSON and
   adds tenure and `is_highlighted`.
4. The Flutter controller applies search, filter and sort, then the screen redraws.

Creating and editing pass through `EmployeeRequest`, which holds all validation rules.

## AI-assisted, specification-driven process

Built with Claude Code. The specification was written first, then the API and app were
implemented against it. Its requirement IDs (`R1`, `R2`, …) appear in the test names, so each
rule can be traced from spec to test.

## Limitations

There is no authentication, so the API should not be deployed publicly as is. The list is
returned without pagination, which suits hundreds to a few thousand employees.

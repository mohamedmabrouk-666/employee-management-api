# Employee Management API

A Flask REST API for managing employees and departments. The application uses MySQL through Flask-SQLAlchemy and is intended as a developer handoff for local DevOps practice.

## Features

- Employee create, read, update, and delete (CRUD)
- Department creation and listing
- Employee search and pagination
- Application and database health endpoints
- Environment-based database configuration
- Automated API tests

## Requirements

- Ubuntu Linux
- Python 3.10+
- MySQL Server 8+
- Git

## 1. Create the MySQL database and application user

Log in to MySQL as an administrator:

```bash
sudo mysql
```

Run the following SQL (replace the example password):

```sql
CREATE DATABASE employee_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE USER 'app_user'@'localhost' IDENTIFIED BY 'CHANGE_THIS_PASSWORD';

GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX
ON employee_db.* TO 'app_user'@'localhost';

EXIT;
```

If MySQL runs on another host, create the user with an appropriate host restriction and configure network access. Do not expose MySQL publicly.

## 2. Set up the Python environment

```bash
sudo apt update
sudo apt install -y python3 python3-venv python3-pip

python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
```

## 3. Configure the application

```bash
cp .env.example .env
nano .env
```

Set `DATABASE_URL` to your own MySQL credentials:

```text
mysql+pymysql://USERNAME:PASSWORD@HOST:3306/DATABASE_NAME
```

For this local example:

```text
mysql+pymysql://app_user:CHANGE_THIS_PASSWORD@127.0.0.1:3306/employee_db
```

If the password contains reserved URL characters (such as `@`, `/`, `#`, or `:`), URL-encode those characters.

## 4. Create the database tables

```bash
python init_db.py
```

This creates tables from the SQLAlchemy models if they do not already exist. It does not update existing table schemas. Use migrations for schema changes.

## 5. Start the API

```bash
python run.py
```

The API listens on `http://127.0.0.1:5000`.

For a local production-like WSGI run (after activating the virtual environment):

```bash
gunicorn --bind 0.0.0.0:5000 "app:create_app()"
```

## API endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/health` | Application health |
| GET | `/health/db` | Database connectivity check |
| GET | `/api/v1/departments` | List departments |
| POST | `/api/v1/departments` | Create department |
| GET | `/api/v1/employees` | List employees |
| POST | `/api/v1/employees` | Create employee |
| GET | `/api/v1/employees/<id>` | Get one employee |
| PUT | `/api/v1/employees/<id>` | Update employee |
| DELETE | `/api/v1/employees/<id>` | Delete employee |

Employee list query parameters:

- `search`: match first name, last name, or email
- `department_id`: filter by department
- `page`: page number (default 1)
- `per_page`: page size (default 20, maximum 100)

## Example requests

Create a department:

```bash
curl -X POST http://127.0.0.1:5000/api/v1/departments \
  -H "Content-Type: application/json" \
  -d '{"name":"Engineering"}'
```

List departments:

```bash
curl http://127.0.0.1:5000/api/v1/departments
```

Create an employee (use the department ID returned above):

```bash
curl -X POST http://127.0.0.1:5000/api/v1/employees \
  -H "Content-Type: application/json" \
  -d '{"first_name":"Ahmed","last_name":"Ali","email":"ahmed@example.com","job_title":"Junior Engineer","department_id":1}'
```

List employees:

```bash
curl http://127.0.0.1:5000/api/v1/employees
```

Search employees:

```bash
curl "http://127.0.0.1:5000/api/v1/employees?search=Ahmed&page=1&per_page=10"
```

Check database connectivity:

```bash
curl http://127.0.0.1:5000/health/db
```

## Run tests

```bash
pytest -v
```

Tests use a temporary SQLite database, so they do not need your local MySQL instance.

## Notes for the DevOps engineer

This repository intentionally does not include Docker, Terraform, Ansible, CI/CD, Kubernetes, or monitoring configuration. Add those as separate DevOps layers while keeping the application code stable.

Before production use, add authentication and authorization, stronger input validation, structured logging, database migrations, secrets management, HTTPS, rate limiting, and a production deployment configuration. Do not use the example credentials in production.

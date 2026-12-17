# ERP API

Spring Boot 3.3 / Java 21 REST API backed by MySQL 8, MyBatis-Plus and Flyway.

## Run with Docker

From the repository root: `docker compose up --build`. The API is available at `http://localhost:8080/api/v1` and Flyway creates the schema and demo data on startup.

## Run locally

Start MySQL 8 and create an empty database `erp_backend_dev`, then from `backend/` run `mvn spring-boot:run -Dspring-boot.run.profiles=dev`. Override `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, and `JWT_SECRET` for your environment. This backend requires its own schema; it is incompatible with the separate DBA design under `database/flyway`. Use a random JWT secret of at least 32 bytes outside development.

The demo administrator is `admin`, with password `password` after Flyway migration V4. The other seeded users have an unverified password hash and require a separate password reset before use.

## API

All endpoints use `{ "code": 0, "message": "成功", "data": ..., "traceId": "..." }` on success. Authentication uses `Authorization: Bearer <token>`. Submit and approval require a unique `Idempotency-Key` header.

- `POST /api/v1/auth/login`, `GET /api/v1/auth/me`
- `GET /api/v1/employees`, `GET /api/v1/employees/{id}` (ADMIN)
- `GET|POST /api/v1/partners`, `GET /api/v1/partners/{id}` (partner create: ADMIN)
- `GET|POST /api/v1/contracts`, `GET /api/v1/contracts/{id}`
- `POST /api/v1/contracts/{id}/submit`, `POST /api/v1/contracts/{id}/approve`
- `POST /api/v1/contracts/{id}/invoices`
- `GET /api/v1/projects`, `GET /api/v1/inventory`, `POST /api/v1/inventory/{id}/outbound`
- `GET /api/v1/dashboard`

All business writes record an audit entry. Contracts start in DRAFT; the state machine allows DRAFT → PENDING_APPROVAL → APPROVED/REJECTED. Approval separation is enforced regardless of role. Conditional SQL updates prevent invoice and stock overrun under concurrent requests.

Run tests from `backend/` with `mvn test`.

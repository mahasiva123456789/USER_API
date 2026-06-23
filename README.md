# user-auth

Simple Spring Boot 3 / Java 21 app with 4 endpoints: **register, login, patch role, delete account**.
No JWT — login just validates the username/password (BCrypt hashed) and returns the user.

## Stack
- Java 21
- Spring Boot 3.4.1 (Spring Framework 6)
- Spring Web, Spring Data JPA, Spring Validation, Actuator
- Spring Security (used only for BCrypt password hashing; all endpoints are open)
- H2 in-memory database (dev) / PostgreSQL (prod)
- Maven, Docker

## Run locally (dev — H2 in-memory)
```bash
mvn spring-boot:run
```
App starts on `http://localhost:8080`. The H2 console is at `http://localhost:8080/h2-console`
(JDBC URL `jdbc:h2:mem:userdb`, user `sa`, no password).

Data is wiped on every restart in this mode.

## Endpoints

| # | Method | Path                     | Body                          | Description            |
|---|--------|--------------------------|-------------------------------|------------------------|
| 1 | POST   | `/api/auth/register`     | `{username, password}`        | Create a user (role USER) |
| 2 | POST   | `/api/auth/login`        | `{username, password}`        | Validate credentials   |
| 3 | PATCH  | `/api/users/{id}/role`   | `{role}` (`USER` / `ADMIN`)   | Change a user's role   |
| 4 | DELETE | `/api/users/{id}`        | —                             | Delete the account     |

## Example requests

```bash
# 1. Register
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"alice","password":"secret123"}'

# 2. Login
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"alice","password":"secret123"}'

# 3. Patch role (e.g. promote user 1 to ADMIN)
curl -X PATCH http://localhost:8080/api/users/1/role \
  -H "Content-Type: application/json" \
  -d '{"role":"ADMIN"}'

# 4. Delete account
curl -X DELETE http://localhost:8080/api/users/1
```

---

# Deployment

> The endpoint **paths never change** (`/api/auth/register`, etc.) — they are relative.
> Only the **host** changes (e.g. `https://your-domain.com/api/auth/register`) and the
> **database config**, which is read entirely from environment variables.

## Profiles
| Profile | Database | Activated by |
|---------|----------|--------------|
| default (dev) | H2 in-memory | nothing (the default) |
| `prod` | PostgreSQL | `SPRING_PROFILES_ACTIVE=prod` |

## Environment variables (prod)
| Variable | Meaning | Default |
|----------|---------|---------|
| `SPRING_PROFILES_ACTIVE` | set to `prod` to use PostgreSQL | — |
| `DATABASE_URL` | JDBC URL, e.g. `jdbc:postgresql://host:5432/userdb` | `jdbc:postgresql://localhost:5432/userdb` |
| `DB_USERNAME` | DB user | `postgres` |
| `DB_PASSWORD` | DB password | `postgres` |
| `PORT` | HTTP port (many hosts inject this) | `8080` |
| `DDL_AUTO` | Hibernate schema mode | `update` |

## Option A — Docker Compose (app + PostgreSQL, one command)
```bash
cp .env.example .env      # edit DB_PASSWORD
docker compose up --build
```
App: `http://localhost:8080`  ·  Health check: `http://localhost:8080/actuator/health`

## Option B — Docker image only (DB hosted elsewhere)
```bash
docker build -t user-auth .
docker run -p 8080:8080 \
  -e SPRING_PROFILES_ACTIVE=prod \
  -e DATABASE_URL=jdbc:postgresql://<db-host>:5432/userdb \
  -e DB_USERNAME=<user> \
  -e DB_PASSWORD=<password> \
  user-auth
```

## Option C — Build a jar and run on a server
```bash
mvn clean package -DskipTests
SPRING_PROFILES_ACTIVE=prod \
DATABASE_URL=jdbc:postgresql://<db-host>:5432/userdb \
DB_USERNAME=<user> DB_PASSWORD=<password> \
java -jar target/user-auth-0.0.1-SNAPSHOT.jar
```

## Option D — PaaS (Render / Railway / Heroku / Fly.io)
1. Push this repo (the `Dockerfile` is auto-detected).
2. Provision a PostgreSQL add-on.
3. Set the env vars from the table above (`SPRING_PROFILES_ACTIVE=prod`, `DATABASE_URL`, `DB_USERNAME`, `DB_PASSWORD`). Most platforms supply `PORT` automatically.
4. Point health checks at `/actuator/health`.

## Production hardening notes
- This app has **no authentication on the endpoints** (no JWT/sessions) — anyone can call `PATCH role` and `DELETE`. Add auth before exposing it publicly.
- `DDL_AUTO=update` auto-creates tables on first boot. For real production, set it to `validate` and manage schema with Flyway/Liquibase.
- Always run behind HTTPS (the platform/load balancer usually terminates TLS).

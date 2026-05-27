# backend_credential_test

Go (Gin) API for the **Credential Cloud** assignment. Used with **frontend_credential_test** when `APP_DATA_MODE=api`.

Production reference (do not edit unless told): `backend/`

---

## What this repo is

- REST API for credentials (CRUD), events (picker), and related data.
- **JWT auth** is enabled on protected `/api/v1` routes. The frontend BFF auto-logs in with the seed user in API mode when no browser token is set (see `frontend/shared/auth/resolve-backend-token.ts`).
- **No `docker-compose`** in this repo — use your own PostgreSQL and MinIO (or cloud equivalents).
- **No deploy files** — host the API yourself if needed for Vercel integration.

---

## Prerequisites

- Go 1.21+
- PostgreSQL
- MinIO or S3-compatible storage (for file features)

---

## Quick start

1. Copy environment file:

```bash
cp .env.example .env
```

2. Edit `.env` — set `DB_*`, `MINIO_*`, `JWT_SECRET`, `CORS_ALLOWED_ORIGINS`.

3. Run migrations:

```bash
make migrate-up
```

4. Start API:

```bash
make run
```

- API: **http://localhost:8080**
- Health: **GET /health**
- Ready: **GET /readyz**

---

## Connect frontend

In `frontend_credential_test/.env.local`:

```env
APP_DATA_MODE=api
NEXT_PUBLIC_APP_DATA_MODE=api
AUTH_API_BASE_URL=http://localhost:8080
AUTH_SECRET=dev-assignment-secret-change-me
```

`AUTH_SECRET` should match `JWT_SECRET` in this repo’s `.env` if the frontend uses session signing.

Ensure `CORS_ALLOWED_ORIGINS` includes `http://localhost:3000` (see `.env.example`).

---

## Assignment requirements (summary)

### Credential API (primary)

| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/v1/credentials` | List (`page`, `page_size`) |
| GET | `/api/v1/credentials/:id` | Get one |
| POST | `/api/v1/credentials` | Create |
| PUT | `/api/v1/credentials/:id` | Update |
| DELETE | `/api/v1/credentials/:id` | Delete |

### Related (frontend Other credential flow)

| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/v1/events` | Event list for Other credential form |

### Backend expectations (from assignment brief)

- Proper API integration and database persistence.
- Validation and clear error responses.
- Stable behavior on create / update / delete.
- **`is_private`** field on credentials — must align with frontend public/private and share rules:
  - **Public:** credential can be exposed for share flow.
  - **Private:** public or anonymous access via share must be **rejected or redacted**.

### Privacy implementation

| Layer | File |
|-------|------|
| Model | `internal/models/credential.go` (`is_private`) |
| Service | `internal/services/credential_service.go` |
| Handler | `internal/handlers/credential_handler.go` |
| Tests | `tests/credential_*_test.go` |

Candidates should add or update tests for create, privacy, and share-related behavior as needed.

### Metaverse credentials

- Frontend disables **creating** Metaverse credentials.
- Backend should not expose an easy bypass (e.g. undocumented create path) if product rules forbid it.

---

## Project structure (main files)

```text
cmd/api/main.go
internal/
  handlers/credential_handler.go
  services/credential_service.go
  repositories/credential_repository.go
  models/credential.go
  routes/credential_routes.go
  routes/event_routes.go
  database/migrations/
  database/seed.go
tests/
  credential_handler_test.go
  credential_service_test.go
```

---

## Makefile commands

```bash
make run          # Start API
make build        # Build binary
make test         # Run all tests
make migrate-up   # Apply migrations
make migrate-down # Roll back migrations
make deps         # go mod download / tidy
```

---

## Environment variables (.env.example)

| Variable | Purpose |
|----------|---------|
| `SERVER_PORT` | Default `8080` |
| `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` | PostgreSQL |
| `JWT_SECRET` | Token signing (if auth enabled later) |
| `MINIO_*` | Object storage |
| `CORS_ALLOWED_ORIGINS` | Must include frontend dev URL |

---

## Deploy

Not included in this repo. Options:

- Railway, Fly.io, Render, AWS, etc.
- Provide the public URL as `AUTH_API_BASE_URL` on Vercel for **frontend_credential_test**.

---

## QA checklist (before submit)

Manual E2E checklist lives in the **frontend** repository (`docs/QA_CHECKLIST.md`). Automated backend checks: `./scripts/qa-verify.sh`.

- [ ] `make test` passes (update credential tests if you change behavior)
- [ ] CRUD works via API client or frontend in API mode
- [ ] `is_private` saved and returned correctly
- [ ] Private credentials not exposed via public/share access (define contract with frontend)
- [ ] Events list works for Other credential form
- [ ] No secrets committed (`.env` in `.gitignore`)

---

## Pair with frontend

| Repo | Role |
|------|------|
| **frontend_credential_test** | Next.js UI — mock or API mode |
| **backend_credential_test** | This API |

See `frontend_credential_test/README.md` for UI setup and Figma requirements.

# AGENTS.md — Development Standards and Rules

Read this file at the beginning of every development session before making any changes.

---

## 1. Project Overview

Multi-vendor e-commerce marketplace built with Ruby on Rails and React.
Portfolio project demonstrating professional full-stack development.

**Local path:** `~/personal-projects/marketplace`
**Repository:** https://github.com/rajveer0552/Multi-vendor-Marketplace

---

## 2. Technology Stack

| Layer | Technology |
|---|---|
| Ruby | 3.2.11 |
| Rails | 7.1.6 |
| Database | PostgreSQL 16 |
| Cache/Queue | Redis 7 |
| Frontend | React + Vite + JavaScript |
| Styling | Bootstrap + custom CSS |
| Auth | Devise (session-based) |
| Authorization | Pundit |
| File Storage | ActiveStorage |
| Backend Tests | RSpec + FactoryBot + Shoulda Matchers |
| Coverage | SimpleCov |
| Backend Lint | RuboCop |
| Frontend Tests | Vitest + React Testing Library |
| Frontend Lint | ESLint |
| Infrastructure | Docker Compose |
| Version Control | Git + GitHub |

Do not upgrade Ruby, Rails, React, PostgreSQL, or existing dependencies.
Do not introduce new gems or npm packages unless there is a clear technical requirement.

---

## 3. Local Environment

| Service | Port |
|---|---|
| Rails | 3001 |
| React (Vite) | 5173 |
| PostgreSQL | 5434 (Docker) |
| Redis | 6380 (Docker) |

- Development database: `marketplace_development`
- Test database: `marketplace_test`
- Node version: managed via `.nvmrc`
- Start services: `bin/dev`

Do not change system-wide Ruby or Node versions.
Do not modify other projects, Docker containers, or global configuration.
Do not delete database volumes.
Never run destructive database commands against development or production databases.

---

## 4. Architecture Standards

Follow a layered Rails architecture:

| Layer | Purpose |
|---|---|
| Controllers | HTTP request/response handling only |
| Models | Associations, validations, domain behaviour |
| Service objects | Complex multi-step business operations |
| Query objects | Filtering, sorting, reporting queries |
| Policies (Pundit) | Authorization rules |
| Serializers | Consistent JSON API responses |
| Background jobs | Asynchronous processing |
| Mailers | Email templates |

**Directory conventions:**

```
app/models/
app/controllers/api/v1/
app/services/
app/queries/
app/policies/
app/serializers/
app/jobs/
app/mailers/
app/channels/

frontend/src/api/
frontend/src/components/
frontend/src/context/
frontend/src/hooks/
frontend/src/pages/
frontend/src/routes/
frontend/src/utils/
frontend/src/styles/
frontend/src/test/
```

Match existing naming conventions. Do not create duplicate directory structures.

---

## 5. Database Standards

Every migration must consider:

- Foreign keys
- NOT NULL constraints
- Unique indexes
- Check constraints
- Appropriate column types
- Query indexes
- Transaction boundaries
- Concurrent update safety
- Referential integrity
- Historical record preservation

**Money:** Use `decimal` columns with `precision: 12, scale: 2` or integer minor units.
Never use floating-point for monetary values.

**No cascade deletes** on financial or historical order records.

**Use immutable snapshots** for: order product names, SKUs, prices, addresses, commission rates, discounts, tax amounts.

**Row-level locking** (`lock!`) for inventory and financial operations requiring concurrency safety.

---

## 6. Security and Authorization Standards

Every protected endpoint must authenticate and authorize.

Use existing Devise + Pundit integration.

| Role | Permitted actions |
|---|---|
| Customer | Own profile, own addresses, own cart, own orders, own wishlist, own reviews, eligible cancellations/returns |
| Vendor | Own products, own inventory, own vendor orders, own fulfilment, own earnings, own Stripe Connect onboarding |
| Admin | Categories, vendor approvals, product moderation, all orders, refunds, marketplace reports, account management |

**Never trust frontend-supplied:**
- Role or user ID
- Vendor ID
- Payment status
- Product price
- Order amount

Always scope records to the authenticated user's permitted access.

---

## 7. API Conventions

Base namespace: `api/v1`
Base controller: `app/controllers/api/v1/base_controller.rb`

Standard response patterns:
- `200 OK` — successful read
- `201 Created` — successful create
- `204 No Content` — successful delete with no body
- `400 Bad Request` — missing required parameter
- `401 Unauthorized` — not authenticated
- `403 Forbidden` — authenticated but not authorized
- `404 Not Found` — record not found
- `409 Conflict` — uniqueness violation
- `422 Unprocessable Content` — validation failure

Error response shape: `{ error: "message" }` or `{ errors: ["message1", "message2"] }`

Rescue-from handlers are defined in `BaseController`. Add new rescue-from entries there.

---

## 8. Testing Standards

Every feature must include:

- Model specs (validations, associations, business logic)
- Policy specs (all role + action combinations)
- Service specs (happy path and error cases)
- Request specs (HTTP status codes, response bodies, auth/authz)
- Frontend component tests (render, interaction, edge cases)
- Frontend API module tests (request shape, error handling)

For financial and inventory features, additionally test:

- Duplicate requests (idempotency)
- Concurrent requests (database locking)
- Transaction rollback
- Insufficient stock
- Invalid state transitions
- Payment failure scenarios
- Duplicate webhooks
- Partial refunds and refund limits
- Unauthorized access from all role permutations

Use fixed timestamps in tests via `time_helpers.rb`.
Mock external provider requests or use recorded fixtures.
Never make real payment requests in automated tests.
Never remove existing valid tests to get a passing result.
Do not bypass validations or disable security controls to fix failing tests.

**Factories:** `spec/factories/`
**Request auth helper:** `login_as_user(user)` from `spec/support/request_authentication.rb`

---

## 9. Frontend Conventions

API calls: use `apiRequest` from `frontend/src/api/client.js`
Create a dedicated API module per feature under `frontend/src/api/`
Create validators under `frontend/src/utils/`
Pages under `frontend/src/pages/` grouped by role (customer, vendor, admin, catalogue, auth)
Components under `frontend/src/components/` grouped by feature
CSS under `frontend/src/styles/`
Tests under `frontend/src/test/`

Use Bootstrap utility classes. Only add a custom CSS file when needed.
Use `useState`, `useEffect`, `useCallback` following existing hook patterns.
Show Loader during async operations, ErrorAlert on failure, empty-state messages when no data.

---

## 10. Mandatory Verification Commands

Run all checks before marking a milestone complete:

**Backend:**
```bash
cd ~/personal-projects/marketplace
bundle exec rubocop
bundle exec rspec
bin/rails zeitwerk:check
bin/rails db:migrate:status
```

**Frontend:**
```bash
cd ~/personal-projects/marketplace/frontend
nvm use
npm run lint
npm run test
npm run build
```

**Git:**
```bash
git status
git diff --stat
git diff --check
```

Do not claim tests passed unless commands were executed successfully.
Report exact blockers if a command cannot run.

---

## 11. Git and Pull Request Standards

- Create a dedicated feature branch from an up-to-date `main`.
- Branch naming: `feature/<kebab-case-name>`
- Do not push directly to `main`.
- Do not force-push or rewrite history.
- Do not automatically merge pull requests.

**Commit message format:**
```
<verb> <what> with <key detail>

Examples:
implement customer address management with default address validation
implement transactional checkout and inventory reservation
integrate stripe payment intents and webhook verification
```

**PR description must contain:**
- Summary
- Changes
- Business rules
- Database changes
- API changes
- Testing performed
- Security considerations
- Known limitations
- Manual verification steps

**Never commit:**
`.env`, Rails master key, Stripe keys, database credentials, real customer data,
`node_modules/`, `coverage/`, temporary files, local DB files, build artifacts (unless required).

---

## 12. Definition of Done

A milestone is complete only when all of the following are true:

1. Required backend functionality is implemented.
2. Required frontend functionality is implemented.
3. Database migrations are safe and reversible.
4. Authorization is enforced on every endpoint.
5. Business validations are implemented.
6. Automated backend tests pass.
7. Automated frontend tests pass.
8. All pre-existing tests still pass.
9. `bundle exec rubocop` passes with zero offenses.
10. `npm run lint` passes with zero errors.
11. `bin/rails zeitwerk:check` passes.
12. `npm run build` succeeds.
13. README and relevant documentation are updated.
14. No secrets are introduced.
15. No unrelated functionality is broken.
16. Known limitations are documented.

---

## 13. Mandatory Pre-Session Workflow

Before making any changes in a new session:

1. Read `AGENTS.md`, `ROADMAP.md`, and `PROGRESS.md`.
2. Run `git status` and inspect current branch and diff.
3. Identify any uncommitted changes and preserve them.
4. Run baseline verification and record any existing failures.
5. Read relevant existing code for the feature being implemented.
6. Create an implementation plan before writing code.

---

## 14. Reporting Format

After each milestone provide:

```
## Implementation Summary
## Files Created
## Files Modified
## Database Changes
## API Endpoints
## Business Rules
## Automated Test Results
## Manual Testing Steps
## Known Limitations
## Git Status
## Suggested Commit Message
## Next Milestone
```

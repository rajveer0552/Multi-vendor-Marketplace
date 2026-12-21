# PROGRESS.md — Milestone Tracking

This file tracks completed milestones, current implementation status, test results, known issues, and remaining work.
Update this file at the end of every milestone.

---

## Overall Progress

**Completed:** 8 / 56 milestones (14.3%)
**Current milestone:** Day 9 — Checkout and Order Creation
**Current branch:** `main` (pending PR merge of feature/customer-address-management)

---

## Week 1 — Foundation (Days 1–7) ✅ COMPLETE

All Week 1 features are merged into `main`.

### Day 1 — Project Foundation ✅
- Rails 7.1.6 application with PostgreSQL 16 and Redis 7
- Docker Compose for local infrastructure
- RSpec, FactoryBot, Shoulda Matchers configured
- RuboCop with Rails and RSpec extensions
- SimpleCov coverage reporting
- React + Vite frontend setup

### Day 2 — Authentication and Authorization ✅
- Devise session-based authentication
- CSRF protection via X-CSRF-Token header
- Registration, login, logout endpoints
- Customer, vendor, admin roles (enum)
- Protected React routes with ProtectedRoute component
- Role-based dashboard redirects
- Pundit authorization with ApplicationPolicy

### Day 3 — Vendor Onboarding ✅
- VendorProfile model with business details
- Vendor application submission
- Admin approval and rejection with reason
- Vendor role assignment on approval
- Vendor application status tracking
- VendorProfilePolicy (Pundit)

### Day 4 — Product and Category Management ✅
- Category model with admin CRUD
- Product model with vendor ownership
- ActiveStorage image uploads
- Product SKU (unique per vendor)
- Price in INR with decimal precision
- Product statuses: draft, active, inactive
- ProductPolicy, CategoryPolicy (Pundit)
- Product pagination via Pagination service

### Day 5 — Inventory Management ✅
- Inventory model (one per product)
- Available and reserved quantity tracking
- Stock-in and stock-out operations via AdjustStock service
- InventoryMovement history with actor
- Low-stock threshold configuration
- Stock availability status
- Transactional stock updates with check constraints
- InventoryPolicy (Pundit)

### Day 6 — Public Product Catalogue ✅
- Public product listing (active products from approved vendors)
- Product details page
- CatalogueQuery with search, category filter, vendor filter, price range, availability, sorting
- Pagination
- Public visibility restrictions enforced

### Day 7 — Shopping Cart ✅
- Cart model (one persistent cart per customer)
- CartItem model with quantity validation
- Add, update, remove, clear operations via Carts::Mutation service
- Duplicate product quantity increment
- Inventory availability validation (soft check — stock not reserved)
- Current price calculation with BigDecimal
- CartContext and CartProvider (global React context)
- CartLink in Navbar with item count
- Customer cart page
- CartPolicy (customer-only)

**Week 1 test results (on merge to main):**
- RSpec: 478 examples, 0 failures
- Coverage: 92.15% line coverage
- RuboCop: 0 offenses
- Zeitwerk: OK

---

## Week 2 — Checkout and Order Management (Days 8–14) 🔄 IN PROGRESS

### Day 8 — Customer Address Management ✅ COMPLETE

**Branch:** `feature/customer-address-management`
**Status:** Complete — awaiting PR review and merge

**Implemented:**
- Address model with 7 required fields + optional address_line_2
- Database migration with partial unique indexes for default_shipping and default_billing per user
- Check constraints: country = 'IN', postal_code regex (6 digits), phone regex (Indian mobile)
- AddressPolicy (Pundit) — customer-only CRUD on own addresses
- AddressesController with CRUD + set_default_shipping + set_default_billing endpoints
- Addresses::SetDefault service (transactional default switching)
- AddressSerializer (plain Ruby)
- Routes: GET/POST/GET/:id/PATCH/:id/DELETE/:id/PATCH set_default_shipping/PATCH set_default_billing
- Frontend: My Addresses page (Addresses.jsx), AddressCard component, AddressForm component
- Navbar "My Addresses" link for customers
- Customer dashboard feature card for addresses
- AppRoutes: /customer/addresses route added

**Test results (actual):**
- RSpec: 599 examples, 0 failures (up from 478 — 121 new tests added)
- Coverage: 92.94% line coverage
- RuboCop: 148 files inspected, no offenses detected
- Zeitwerk: All is good!
- Vitest: 232 tests, 30 test files, all passed
- ESLint: 0 errors
- Vite build: ✅ succeeded

**Files created:**
- `app/models/address.rb`
- `app/controllers/api/v1/addresses_controller.rb`
- `app/policies/address_policy.rb`
- `app/serializers/address_serializer.rb`
- `app/services/addresses/set_default.rb`
- `db/migrate/20261221060926_create_addresses.rb`
- `frontend/src/api/addresses.js`
- `frontend/src/utils/addressValidators.js`
- `frontend/src/components/addresses/AddressCard.jsx`
- `frontend/src/components/addresses/AddressForm.jsx`
- `frontend/src/pages/customer/Addresses.jsx`
- `frontend/src/styles/addresses.css`
- `frontend/src/test/addressApi.test.js`
- `frontend/src/test/addressValidators.test.js`
- `frontend/src/test/AddressCard.test.jsx`
- `frontend/src/test/AddressForm.test.jsx`
- `spec/factories/addresses.rb`
- `spec/models/address_spec.rb`
- `spec/policies/address_policy_spec.rb`
- `spec/services/addresses/set_default_spec.rb`
- `spec/requests/api/v1/addresses_controller_spec.rb`
- `AGENTS.md`
- `ROADMAP.md`
- `PROGRESS.md`

**Files modified:**
- `.rubocop.yml` — added Naming/VariableNumber, Rails/I18nLocaleTexts, Rails/SkipsModelValidations config
- `app/models/user.rb` — added has_many :addresses
- `config/routes.rb` — added addresses resources with member routes
- `db/schema.rb` — updated with addresses table
- `frontend/src/routes/AppRoutes.jsx` — added /customer/addresses route
- `frontend/src/components/layout/Navbar.jsx` — added My Addresses link
- `frontend/src/pages/customer/Dashboard.jsx` — added Addresses feature card

**Known limitations:**
- Only Indian addresses (country = 'IN') are supported (by design for initial implementation)
- Phone validation accepts 10-digit Indian mobile numbers with optional +91 prefix only

### Day 9 — Checkout and Order Creation ⏳ PENDING
### Day 10 — Inventory Reservation and Release ⏳ PENDING
### Day 11 — Multi-Vendor Order Splitting ⏳ PENDING
### Day 12 — Order Lifecycle and Status Management ⏳ PENDING
### Day 13 — Customer Order History ⏳ PENDING
### Day 14 — Vendor and Admin Order Management ⏳ PENDING

---

## Week 3 — Payments, Commissions and Refunds (Days 15–21) ⏳ PENDING

All milestones pending.

---

## Week 4 — Customer Experience and Product Discovery (Days 22–28) ⏳ PENDING

All milestones pending.

---

## Week 5 — Dashboards, Analytics and Administration (Days 29–35) ⏳ PENDING

All milestones pending.

---

## Week 6 — Background Jobs, Emails, Invoices and Real-Time (Days 36–42) ⏳ PENDING

All milestones pending.

---

## Week 7 — API Documentation, Security and Performance (Days 43–49) ⏳ PENDING

All milestones pending.

---

## Week 8 — Final Testing, CI/CD and Deployment (Days 50–56) ⏳ PENDING

All milestones pending.

---

## Known Issues and Technical Debt

- None currently outstanding.

---

## Architecture Decisions Log

| Date | Decision | Reason |
|---|---|---|
| Dec 2026 | Use session-based auth (Devise) rather than JWT | Simpler for same-origin SPA, avoids token refresh complexity |
| Dec 2026 | BigDecimal for all monetary arithmetic | Prevents floating-point rounding errors in cart subtotals |
| Dec 2026 | Soft inventory check on cart add (no reservation) | Reservation deferred to checkout to avoid stale holds |
| Dec 2026 | Plain Ruby serializers (not active_model_serializers) | Keeps serialization explicit and testable without framework magic |

---

## Dependency Notes

- No new gems or npm packages have been introduced beyond the initial setup.
- Stripe gems will be added in Week 3 when payment integration begins.
- Sidekiq gem will be added in Week 6 when background jobs begin.

---

## Test Coverage History

| Milestone | RSpec Examples | Failures | Coverage |
|---|---|---|---|
| Day 7 (main) | 478 | 0 | 92.15% |
| Day 8 (feature branch) | 599 | 0 | 92.94% |

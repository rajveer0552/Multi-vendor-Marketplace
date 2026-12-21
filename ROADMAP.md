# ROADMAP.md — Multi-Vendor Marketplace Development Roadmap

This file contains the complete remaining development roadmap from Day 8 through Day 56.
Read this at the start of every session. Implement one milestone at a time.

---

## Status Overview

| Week | Days | Theme | Status |
|---|---|---|---|
| Week 1 | 1–7 | Foundation, Auth, Vendors, Products, Inventory, Catalogue, Cart | ✅ Complete |
| Week 2 | 8–14 | Addresses, Checkout, Orders, Stock Reservation, Order Lifecycle | 🔄 In Progress |
| Week 3 | 15–21 | Payments, Stripe, Webhooks, Connect, Commissions, Refunds | ⏳ Pending |
| Week 4 | 22–28 | Reviews, Wishlist, Advanced Search, Coupons, Recommendations | ⏳ Pending |
| Week 5 | 29–35 | Vendor Dashboard, Admin Dashboard, Analytics, Returns | ⏳ Pending |
| Week 6 | 36–42 | Background Jobs, Emails, Invoices, ActionCable, Notifications | ⏳ Pending |
| Week 7 | 43–49 | API Docs, GraphQL, DB Optimization, Caching, Security | ⏳ Pending |
| Week 8 | 50–56 | Regression Tests, Demo Data, CI/CD, Deployment, Release | ⏳ Pending |

---

# WEEK 2 — CHECKOUT AND ORDER MANAGEMENT

## Day 8 — Customer Address Management

**Branch:** `feature/customer-address-management`

Implement an Address model associated with User.

**Required fields:**
- user_id
- full_name
- phone
- address_line_1
- address_line_2 (optional)
- city
- state
- postal_code
- country
- default_shipping
- default_billing
- timestamps

**Requirements:**
- Customers can save multiple addresses.
- Customers can create, view, update and delete their own addresses.
- Support separate default shipping and billing addresses.
- First address automatically becomes the default shipping and billing address.
- Only one default shipping address per customer.
- Only one default billing address per customer.
- Changing a default must be transactional.
- Deleting a default should promote another saved address when available.
- Initially support Indian addresses with country code IN.
- Validate required fields, postal code, phone and field lengths.
- Prevent unauthorized access to other customers' addresses.
- Add database foreign keys and partial unique indexes for default addresses.

**API endpoints:**
- `GET    /api/v1/addresses`
- `POST   /api/v1/addresses`
- `GET    /api/v1/addresses/:id`
- `PATCH  /api/v1/addresses/:id`
- `DELETE /api/v1/addresses/:id`
- `PATCH  /api/v1/addresses/:id/set_default_shipping`
- `PATCH  /api/v1/addresses/:id/set_default_billing`

**Frontend:**
- My Addresses page
- Address cards with default badges
- Add address form
- Edit address form
- Delete confirmation
- Set default shipping/billing actions
- Customer dashboard and Navbar links
- Responsive layout, loading, error, and empty states

---

## Day 9 — Checkout and Order Creation

**Branch:** `feature/checkout-order-creation`

**Required models:** Order, OrderItem

**Order fields:**
- customer reference
- unique order number
- currency
- subtotal, shipping_amount, tax_amount, discount_amount, total_amount
- order_status, payment_status
- shipping_address_snapshot (jsonb)
- billing_address_snapshot (jsonb)
- checkout_idempotency_key
- timestamps

**OrderItem fields:**
- order reference
- product reference (nullable for history)
- vendor reference
- product_name_snapshot, sku_snapshot
- unit_price_snapshot, quantity, line_total
- currency

**Requirements:**
- Create checkout from authenticated customer's cart.
- Revalidate all cart items (inactive products, unapproved vendors, unavailable inventory).
- Calculate prices on the backend — never trust frontend prices.
- Store immutable product and address snapshots.
- Generate unique order numbers.
- Idempotent checkout requests using idempotency key.
- Database transactions.
- Do not mark orders paid without verified payment confirmation.

**Day 9 scope:** Implement Order/OrderItem models and checkout preview endpoint.
Do not enable final order placement without the stock reservation from Day 10.

---

## Day 10 — Inventory Reservation and Release

**Branch:** `feature/inventory-reservation`

**Introduce:** InventoryReservation model (if appropriate).

**Requirements:**
- Reserve inventory during order placement with row-level locking.
- Lock multiple rows in deterministic order to prevent deadlocks.
- Prevent overselling.
- Track reservation status: `reserved`, `consumed`, `released`, `expired`.
- Release stock when checkout expires or unpaid order is cancelled.
- Convert reserved stock to consumed stock after payment confirmation.
- Idempotent operations.
- Maintain inventory movement history.
- Implement expiration service (scheduled via background jobs added in Week 6).
- Concurrency tests demonstrating simultaneous checkout cannot oversell.

---

## Day 11 — Multi-Vendor Order Splitting

**Branch:** `feature/multi-vendor-order-splitting`

**Introduce:** VendorOrder model.

**Structure:**
```
Customer Order
  └── VendorOrder A  (Vendor A's items)
  └── VendorOrder B  (Vendor B's items)
```

**Requirements:**
- One customer-facing parent order.
- Separate vendor-specific suborders grouped by vendor.
- Vendor-specific subtotals and fulfilment tracking.
- Commission and vendor earnings fields.
- Vendors cannot view other vendors' order items.
- Deterministic parent order status aggregation.
- Transactional order and vendor order creation.
- Historical pricing and commission snapshots.

---

## Day 12 — Order Lifecycle and Status Management

**Branch:** `feature/order-status-management`

**Order statuses:** `pending_payment`, `confirmed`, `processing`, `partially_shipped`, `shipped`, `delivered`, `cancelled`, `expired`

**Payment statuses:** `pending`, `processing`, `succeeded`, `failed`, `partially_refunded`, `refunded`

**Requirements:**
- Explicit state transition service objects.
- Prevent invalid transitions and duplicate side effects.
- Order status history with actor and timestamp.
- Vendor-specific fulfilment transitions.
- Shipment tracking number and carrier.
- Cancellation only under documented business rules.
- Partial cancellation and refund behaviour defined.

---

## Day 13 — Customer Order History

**Branch:** `feature/customer-order-history`

**APIs:**
- `GET  /api/v1/orders`
- `GET  /api/v1/orders/:id`
- `POST /api/v1/orders/:id/cancel`

**Frontend:** My Orders page, Order details page, status badges, timeline, tracking, cancellation confirmation.

---

## Day 14 — Vendor and Admin Order Management

**Branch:** `feature/vendor-admin-order-management`

**Vendor:** View own vendor orders, filter by fulfilment status, process orders, mark shipped, add tracking.

**Admin:** View all orders, filter by customer/vendor/status, inspect details, monitor failures, record admin actions in audit history.

---

# WEEK 3 — PAYMENTS, COMMISSIONS AND REFUNDS

## Day 15 — Payment Architecture

**Branch:** `feature/payment-architecture`

**Models:** Payment, PaymentAttempt, PaymentEvent

**Requirements:**
- Associate payments with orders.
- Track provider references, amount, currency, status.
- Store safe provider response metadata (no card data).
- Payment processing separate from controllers.
- Idempotency keys.
- Handle provider timeouts and uncertain outcomes.

---

## Day 16 — Stripe Test Payment Integration

**Branch:** `feature/stripe-payment-integration`

**Requirements:**
- Create PaymentIntents on the backend.
- Backend-calculated order amounts only.
- Convert INR to integer minor units.
- Stripe Payment Element or supported secure checkout flow.
- Keep secret keys on the backend only.
- Handle success, failure, processing, and cancelled payments.
- Do not trust frontend payment success as final confirmation.
- Test mode only — no real card details.

---

## Day 17 — Stripe Webhooks and Idempotency

**Branch:** `feature/stripe-webhooks`

**Requirements:**
- Verify webhook signatures using raw request body.
- Reject invalid signatures.
- Store provider event IDs with unique database constraint.
- Handle duplicate delivery and out-of-order events.
- Process payment state transitions transactionally.
- Consume or release inventory reservations correctly.

---

## Day 18 — Stripe Connect Vendor Onboarding

**Branch:** `feature/stripe-connect-onboarding`

**Requirements:**
- Associate Stripe connected account IDs with vendor profiles.
- Generate secure onboarding links.
- Handle onboarding return and refresh flows.
- Track onboarding completion and payout eligibility.
- Handle `account.updated` events.
- If Stripe Connect is unavailable for Indian accounts, implement a documented test adapter.

---

## Day 19 — Platform Commission and Vendor Earnings

**Branch:** `feature/platform-commission`

**Requirements:**
- Configurable commission percentage.
- Commission snapshots on orders.
- Exact monetary calculations with explicit rounding strategy.
- Vendor earnings ledger.
- Track refunds and commission reversals.

---

## Day 20 — Vendor Transfers and Payout Tracking

**Branch:** `feature/vendor-payout-management`

**Requirements:**
- Evaluate separate charges and transfers for multi-vendor payments.
- Track transfer status, vendor payable balance, and settlement eligibility.
- Handle transfer failures and reversals.
- Auditable financial ledger.
- Test mode only.

---

## Day 21 — Refunds and Payment Reconciliation

**Branch:** `feature/refunds-reconciliation`

**Requirements:**
- Full and partial refunds (by amount and by order item).
- Refund eligibility validation.
- Refund idempotency and webhook handling.
- Vendor earnings adjustment and commission reversal.
- Never refund more than remaining refundable amount.
- Prevent concurrent duplicate refunds.

---

# WEEK 4 — CUSTOMER EXPERIENCE AND PRODUCT DISCOVERY

## Day 22 — Product Reviews and Ratings

**Branch:** `feature/product-reviews`

Review model with rating 1–5, title, description, verified purchase indicator.
Only customers with eligible delivered purchases can review.
Admin moderation. Average rating and review count on products.

---

## Day 23 — Wishlist Management

**Branch:** `feature/customer-wishlist`

Add/remove products from wishlist. Move wishlist item to cart. Persistent wishlist.
Wishlist page, product card buttons, Navbar integration. Customer-only authorization.

---

## Day 24 — Advanced Product Search

**Branch:** `feature/advanced-product-search`

Prefer PostgreSQL full-text search and pg_trgm before Elasticsearch.
GIN indexes, search ranking, typo tolerance, search suggestions.
Search by product name, SKU, description, category, and vendor.

---

## Day 25 — Advanced Filtering and Sorting

**Branch:** `feature/advanced-catalogue-filters`

Rating filters, price ranges, category, vendor, stock availability.
Popularity, best-rated, newest, relevance sorting.
Pagination, URL-based filter state. Avoid N+1 queries.

---

## Day 26 — Coupons and Discounts

**Branch:** `feature/coupons-discounts`

Fixed amount and percentage discounts. Minimum order amount. Maximum discount cap.
Start/expiry dates. Usage limits per platform and per customer.
Transactional usage tracking. Revalidate at checkout. Discount snapshots.

---

## Day 27 — Product Recommendations

**Branch:** `feature/product-recommendations`

Related products by category, same-vendor products, popular products, recently viewed, top-rated.
Database-driven only — no paid AI services.

---

## Day 28 — Customer Experience Improvements

**Branch:** `feature/customer-experience`

Responsive storefront, loading skeletons, empty states, accessibility improvements,
product image gallery, checkout usability, customer dashboard, profile management.

---

# WEEK 5 — DASHBOARDS, ANALYTICS AND ADMINISTRATION

## Day 29 — Vendor Sales Dashboard

**Branch:** `feature/vendor-sales-dashboard`

Total sales, orders, revenue, commission, net earnings, refund totals, best-selling products, recent orders.
All metrics scoped to authenticated vendor.

---

## Day 30 — Vendor Financial Dashboard

**Branch:** `feature/vendor-financial-dashboard`

Earnings ledger, commission breakdown, pending balance, transfer history, refund deductions, settlement status.
Date-range filters, pagination, CSV export.

---

## Day 31 — Admin Marketplace Dashboard

**Branch:** `feature/admin-marketplace-dashboard`

Total customers, vendors, products, orders, GMV, platform revenue, refund totals, failed payments, low-stock.
Database aggregation — do not load large datasets into Ruby memory.

---

## Day 32 — Reporting and Analytics

**Branch:** `feature/marketplace-reporting`

Daily/weekly/monthly sales reports, revenue by vendor and category, top-selling products.
Date-range filtering, CSV exports, efficient aggregate queries.

---

## Day 33 — Admin User and Vendor Management

**Branch:** `feature/admin-user-management`

Customer and vendor listing, search, filters, account status management.
Vendor suspension and reactivation. Product moderation. Administrative audit history.
Document effects of suspension on existing orders and product visibility.

---

## Day 34 — Returns and Cancellation Management

**Branch:** `feature/returns-management`

Customer return requests, return reasons, vendor and admin review, approval/rejection.
Return status history, refund initiation, restocking after confirmed receipt.
Partial order returns. Keep returns, refunds, and inventory consistent.

---

## Day 35 — Dashboard and Reporting Optimization

**Branch:** `feature/dashboard-optimization`

Query objects, efficient aggregation, appropriate indexes, pagination.
Redis-backed caching where useful. Cache invalidation. Loading states. Responsive charts.

---

# WEEK 6 — BACKGROUND JOBS, EMAILS, INVOICES AND REAL-TIME FEATURES

## Day 36 — Sidekiq Background Job Infrastructure

**Branch:** `feature/sidekiq-infrastructure`

Integrate Sidekiq with existing Redis (port 6380).
Configure queues, priorities, retry policies. Idempotent jobs.
Enqueue only after database transaction commit. Protect Sidekiq dashboard with admin auth.

---

## Day 37 — Email Notifications

**Branch:** `feature/email-notifications`

ActionMailer for: welcome, vendor application, approval/rejection, order confirmation, payment confirmation/failure, shipment, delivery, cancellation, refund.
Background job delivery. Development mail config without paid provider.

---

## Day 38 — Inventory and Operational Jobs

**Branch:** `feature/inventory-background-jobs`

Low-stock notifications, expired reservation cleanup, expired unpaid order cleanup.
Failed payment/refund/transfer reconciliation. Idempotent and safe to run repeatedly.

---

## Day 39 — Invoice PDF Generation

**Branch:** `feature/invoice-generation`

Downloadable PDF invoices from immutable order snapshots.
Unique invoice number, billing info, product descriptions, tax breakdown, payment reference.
Background job generation. ActiveStorage for PDF storage. Customer/vendor/admin auth.
Mark as demonstration documents unless legal requirements are implemented.

---

## Day 40 — ActionCable Real-Time Updates

**Branch:** `feature/realtime-order-updates`

Authenticated ActionCable channels. Redis for broadcasting.
Customer order/payment status updates. Vendor new-order notifications. Inventory low-stock alerts.
Authenticate WebSocket connections. Authorize subscriptions. Broadcast after DB commit.

---

## Day 41 — In-App Notifications

**Branch:** `feature/in-app-notifications`

Notification model with recipient, type, title, message, metadata, read timestamp.
Notification listing, unread count, mark read/all-read, pagination.
Navbar indicator. Real-time updates via ActionCable.

---

## Day 42 — Background Job and Notification Reliability

**Branch:** `feature/background-job-reliability`

Retry handling, duplicate job protection, failure logging, idempotency verification.
Scheduled job documentation. Queue monitoring. Notification deduplication.
Mailer tests, job tests, ActionCable tests, frontend notification tests.

---

# WEEK 7 — API DOCUMENTATION, SECURITY AND PERFORMANCE

## Day 43 — REST API Documentation

**Branch:** `feature/api-documentation`

OpenAPI specification and Swagger-compatible documentation for all endpoints.
Include auth requirements, authorization rules, request params, response examples, pagination, CSRF requirements.

---

## Day 44 — GraphQL API

**Branch:** `feature/graphql-api`

Limited GraphQL API: public catalogue, product details, categories, approved vendors, authenticated customer order history.
Reuse existing business logic and authorization. Pagination. Prevent N+1. Query depth and complexity limits.

---

## Day 45 — Database Performance Optimization

**Branch:** `feature/database-optimization`

Review N+1 queries, missing indexes, composite indexes, query plans.
Use EXPLAIN and EXPLAIN ANALYZE on representative queries.
Document before/after performance measurements.

---

## Day 46 — Redis Caching

**Branch:** `feature/redis-caching`

Cache public categories, product catalogue, product details, ratings, dashboard aggregates.
Explicit cache keys, appropriate TTLs, cache invalidation.
Never cache stock counts for checkout. Never cache private responses across users.

---

## Day 47 — Security Hardening

**Branch:** `feature/security-hardening`

Review: auth, session management, CSRF, CORS, Pundit, BOLA, SQL injection, XSS, mass assignment, file uploads.
Webhook signature verification, rate limiting, brute-force protection, CSP headers.
Evaluate Brakeman and bundler-audit.

---

## Day 48 — Application Performance and Scalability

**Branch:** `feature/application-performance`

Review service object boundaries, query object design, transaction duration, connection pool.
React unnecessary rerenders, bundle size, lazy loading, image optimization.
Use realistic benchmarks.

---

## Day 49 — Observability and Error Handling

**Branch:** `feature/observability`

Structured logs, request IDs, consistent API error responses.
Health check endpoints, DB and Redis readiness checks.
Background job error visibility. Sensitive parameter filtering.
Production error tracking with a suitable free service.

---

# WEEK 8 — FINAL TESTING, DOCUMENTATION, CI/CD AND FREE DEPLOYMENT

## Day 50 — Backend Regression Testing

**Branch:** `feature/backend-regression-tests`

Run and improve all spec types. Target ≥90% meaningful line coverage.
Test all critical workflows end-to-end. No superficial tests for coverage inflation.

---

## Day 51 — Frontend Regression Testing

**Branch:** `feature/frontend-regression-tests`

Component tests, API client tests, form validation, context, auth, cart, checkout, order, dashboard, payment error, notification tests.
Test responsive behaviour and accessibility. E2E tests if lightweight tool is available.

---

## Day 52 — Demo Data and Portfolio Documentation

**Branch:** `feature/demo-data-documentation`

Safe and repeatable demo seeds: admin, customers, approved vendors, pending vendor, categories, products, inventory, orders, reviews, notifications.
Fictional data only. No real credentials.

Update README with: overview, features, stack, architecture diagram, ER diagram, installation, Docker, env vars, testing, API docs, demo accounts, payment test instructions, screenshots, known limitations, deployment.

---

## Day 53 — GitHub Actions CI/CD

**Branch:** `feature/github-actions-ci`

Backend pipeline: Ruby setup, install deps, start PG and Redis, prepare DB, RuboCop, RSpec, Zeitwerk, security scans.
Frontend pipeline: Node setup, `npm ci`, ESLint, Vitest, production build.
Run on PRs and main. Cache dependencies. GitHub Secrets for sensitive values.

---

## Day 54 — Production Configuration

**Branch:** `feature/production-configuration`

Review: production DB config, Redis, Rails secrets, session cookies, HTTPS, allowed hosts, CSRF trusted origins, CORS, ActiveStorage, WebSocket, background workers, asset compilation, health checks, logging.

---

## Day 55 — Free Cloud Deployment

**Branch:** `feature/free-cloud-deployment`

Verify current free-tier availability before selecting providers.
Candidates: Rails hosting (suitable genuinely free host), React (Vercel/Cloudflare Pages), PostgreSQL (Neon/Supabase), Redis (Upstash), Images (Cloudinary), CI/CD (GitHub Actions).
Document limitations: sleeping instances, restricted storage, limited background jobs.
Do not activate paid plans. Do not enter billing information without explicit user approval.
Stripe test mode only.

---

## Day 56 — Final Production Smoke Testing and Release

**Branch:** `feature/final-release`

Verify deployed application end-to-end: all features, HTTPS, DB, sessions, secure cookies, background jobs, error handling.
Confirm no exposed secrets or unauthorized access. Verify free-tier usage limits.
Prepare final release summary and GitHub release.

---

## Week 2 Acceptance Criteria

- Customers can manage addresses.
- Customers can review checkout.
- Order creation is transactional and idempotent.
- Inventory cannot be oversold.
- Orders support multiple vendors.
- Customers can view order history.
- Vendors can manage their own fulfilment.
- Admins can monitor orders.
- All automated tests and lint checks pass.

# Stripe Webhook Setup Guide

Webhooks are how Stripe notifies your backend that a payment succeeded or failed.
Without webhooks, your app never knows when to confirm an order.

This guide covers free local testing using Stripe CLI and production setup.

---

## How Webhooks Work

```
Customer pays on frontend
        ↓
Stripe charges the card
        ↓
Stripe sends HTTP POST to your webhook endpoint
        ↓
Your backend verifies the signature
        ↓
Order gets confirmed + inventory consumed
```

The webhook endpoint in this project is:
```
POST /api/v1/webhooks/stripe
```

---

## Part 1 — Local Development (Free, No Server Needed)

### Step 1 — Install Stripe CLI

The Stripe CLI forwards real Stripe webhook events to your local machine for free.

**Ubuntu / Debian:**
```bash
curl -s https://packages.stripe.dev/api/security/keypair/stripe-cli-gpg/public \
  | gpg --dearmor \
  | sudo tee /usr/share/keyrings/stripe.gpg > /dev/null

echo "deb [signed-by=/usr/share/keyrings/stripe.gpg] \
  https://packages.stripe.dev/stripe-cli-debian-local stable main" \
  | sudo tee /etc/apt/sources.list.d/stripe.list

sudo apt update
sudo apt install stripe
```

**Verify installation:**
```bash
stripe --version
# Should print: stripe version x.x.x
```

### Step 2 — Log In to Stripe CLI

```bash
stripe login
```

This opens a browser. Log in with your Stripe account and click **Allow access**.
You will see: `Done! The Stripe CLI is configured for your account`

### Step 3 — Get Your Local Webhook Signing Secret

```bash
stripe listen --print-secret
```

This prints a secret like:
```
whsec_test_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

Copy this. This is your **local webhook secret** — different from your production one.

### Step 4 — Add the Webhook Secret to Rails Credentials

```bash
cd ~/personal-projects/marketplace
EDITOR="nano" bin/rails credentials:edit
```

Your credentials should now look like this (add `webhook_secret`):
```yaml
stripe:
  secret_key: sk_test_YOUR_SECRET_KEY_HERE
  publishable_key: pk_test_YOUR_PUBLISHABLE_KEY_HERE
  webhook_secret: whsec_test_YOUR_LOCAL_WEBHOOK_SECRET_HERE
```

Save and close (Ctrl+X → Y → Enter in nano).

### Step 5 — Start Everything Together

You need 3 terminals running simultaneously:

**Terminal 1 — Rails backend:**
```bash
cd ~/personal-projects/marketplace
bin/rails s -p 3001
```

**Terminal 2 — React frontend:**
```bash
cd ~/personal-projects/marketplace/frontend
npm run dev
```

**Terminal 3 — Stripe webhook forwarder:**
```bash
stripe listen --forward-to localhost:3001/api/v1/webhooks/stripe
```

You will see:
```
> Ready! Your webhook signing secret is whsec_test_xxx (^C to quit)
```

### Step 6 — Test a Payment

1. Open http://localhost:5173
2. Log in as a customer
3. Add a product to cart → checkout → place order
4. On the payment page, use test card:
   - Card: `4242 4242 4242 4242`
   - Expiry: `12/34`
   - CVC: `123`
5. Submit payment

**What you should see in Terminal 3:**
```
<-- payment_intent.created [evt_xxx]
--> POST http://localhost:3001/api/v1/webhooks/stripe [200]
<-- payment_intent.succeeded [evt_xxx]
--> POST http://localhost:3001/api/v1/webhooks/stripe [200]
```

**What happens in the app:**
- Order status → `confirmed`
- Payment status → `payment_succeeded`
- Inventory reservation → `consumed`

---

## Part 2 — Trigger Webhooks Manually (Without Frontend)

You can trigger test events directly from CLI without going through the UI:

```bash
# Simulate a successful payment
stripe trigger payment_intent.succeeded

# Simulate a failed payment
stripe trigger payment_intent.payment_failed

# List all available triggers
stripe trigger --help
```

---

## Part 3 — Production Setup (When You Deploy)

### Step 1 — Register the Webhook in Stripe Dashboard

1. Log in to https://dashboard.stripe.com
2. Go to **Developers → Webhooks**
3. Click **Add endpoint**
4. Enter your production URL:
   ```
   https://yourdomain.com/api/v1/webhooks/stripe
   ```
5. Select these events:
   - `payment_intent.succeeded`
   - `payment_intent.payment_failed`
   - `payment_intent.canceled`
   - `charge.refunded`
6. Click **Add endpoint**
7. Click on the endpoint → reveal **Signing secret** (`whsec_live_...`)

### Step 2 — Update Production Credentials

Add the production webhook secret to your production credentials or environment:
```bash
STRIPE_WEBHOOK_SECRET=whsec_live_YOUR_PRODUCTION_SECRET
```

---

## Security — Why Signature Verification Matters

Without verification, anyone could send a fake POST request to your webhook endpoint
pretending a payment succeeded and get their order confirmed without paying.

Stripe signs every webhook with your `webhook_secret`. Our implementation:
1. Reads the raw request body (not parsed JSON — parsing destroys the signature)
2. Calls `Stripe::Webhook.construct_event` which verifies the signature
3. Rejects the request with 400 if verification fails

**Never skip signature verification.**

---

## Idempotency — Why We Store Event IDs

Stripe may deliver the same webhook event more than once (network retries).
Without idempotency protection, a single payment could confirm an order twice
or consume inventory twice.

Our implementation stores every processed Stripe event ID in the
`stripe_events` table with a unique constraint. If the same event arrives
again, we return 200 (acknowledge) but skip processing.

---

## Events Handled by This Project

| Stripe Event | What We Do |
|---|---|
| `payment_intent.succeeded` | Confirm order, consume inventory, update payment to succeeded |
| `payment_intent.payment_failed` | Mark payment failed, update order payment status |
| `payment_intent.canceled` | Release inventory reservation, mark payment cancelled |

---

## Troubleshooting

| Problem | Solution |
|---|---|
| `400 No signatures found` | Stripe CLI not running or wrong webhook secret |
| `400 Timestamp outside tolerance` | Your server clock is wrong — sync with NTP |
| `404 on webhook URL` | Server not running or wrong port |
| Order not confirmed after payment | Check Rails logs for errors in webhook processing |
| `500` on webhook | Check `log/development.log` for the full error |

**Check Rails logs:**
```bash
tail -f ~/personal-projects/marketplace/log/development.log
```

**Replay a failed webhook:**
```bash
# In Stripe Dashboard → Webhooks → your endpoint → Recent deliveries → Resend
# Or via CLI:
stripe events resend evt_xxxxxxxxxxxxx
```

---

## Files Involved

| File | Purpose |
|---|---|
| `app/controllers/api/v1/webhooks/stripe_controller.rb` | Receives and processes webhook events |
| `app/models/stripe_event.rb` | Stores processed event IDs (idempotency) |
| `app/services/payments/record_outcome.rb` | Handles payment success/failure logic |
| `config/initializers/stripe.rb` | Loads Stripe API key |
| `app/lib/stripe_config.rb` | Provides webhook_secret to the controller |
| `db/migrate/..._create_stripe_events.rb` | Migration for idempotency table |

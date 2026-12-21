# Stripe Test Mode Setup Guide

This guide walks you through creating a Stripe account, getting test API keys,
and wiring them into this project. Follow every step in order.

---

## Step 1 — Create a Stripe Account

1. Go to **https://stripe.com**
2. Click **Start now** or **Sign up**
3. Enter your email, full name, country (**India**), and a password
4. Verify your email address (Stripe sends a confirmation link)
5. Log in to the Stripe Dashboard

> You do NOT need to activate your account or enter banking details for test mode.
> Test mode works immediately after email verification.

---

## Step 2 — Make Sure You Are in Test Mode

1. After logging in, look at the top-left of the Stripe Dashboard
2. You will see a toggle that says **Test mode** — make sure it is **ON** (the toggle should be active)
3. All keys and transactions in test mode are completely free and safe

---

## Step 3 — Get Your Test API Keys

1. In the Stripe Dashboard, go to **Developers → API keys**
   - Direct URL: https://dashboard.stripe.com/test/apikeys

2. You will see two keys:

   | Key | Starts with | Purpose |
   |---|---|---|
   | Publishable key | `pk_test_` | Safe to use in frontend JavaScript |
   | Secret key | `sk_test_` | Backend only — never expose to frontend |

3. Copy both keys — you will need them in Step 5

---

## Step 4 — Get Your Webhook Signing Secret (for Day 17)

You need this for the webhook endpoint (implemented in Day 17).
You can set it up now so it is ready.

1. In Stripe Dashboard, go to **Developers → Webhooks**
2. Click **Add endpoint**
3. For local development, use the Stripe CLI (see Step 6 below)
4. For the endpoint URL, enter your deployed URL later:
   ```
   https://yourdomain.com/api/v1/webhooks/stripe
   ```
5. Select these events to listen to:
   - `payment_intent.succeeded`
   - `payment_intent.payment_failed`
   - `payment_intent.canceled`
   - `charge.refunded`
6. Click **Add endpoint**
7. Click on the endpoint and reveal the **Signing secret** — it starts with `whsec_`
8. Copy it

---

## Step 5 — Add Keys to the Rails Project

**NEVER** put real keys directly in code or commit them to Git.
Use Rails encrypted credentials.

### Option A — Rails Credentials (Recommended)

```bash
cd ~/personal-projects/marketplace

# Open the encrypted credentials file
EDITOR="nano" bin/rails credentials:edit
```

Add this block to the file (replace with your actual keys):

```yaml
stripe:
  secret_key: sk_test_YOUR_SECRET_KEY_HERE
  publishable_key: pk_test_YOUR_PUBLISHABLE_KEY_HERE
  webhook_secret: whsec_YOUR_WEBHOOK_SECRET_HERE
```

Save and close the file. Rails encrypts it automatically using `config/master.key`.

> `config/master.key` is already in `.gitignore` — it is never committed.
> `config/credentials.yml.enc` IS committed — it is safe because it is encrypted.

### Option B — Environment Variables (Alternative)

If you prefer environment variables, add these to your shell or a `.env` file
(make sure `.env` is in `.gitignore`):

```bash
export STRIPE_SECRET_KEY=sk_test_YOUR_SECRET_KEY_HERE
export STRIPE_PUBLISHABLE_KEY=pk_test_YOUR_PUBLISHABLE_KEY_HERE
export STRIPE_WEBHOOK_SECRET=whsec_YOUR_WEBHOOK_SECRET_HERE
```

The app reads both sources automatically — credentials take priority over env vars.
See `config/initializers/stripe.rb` for the exact loading logic.

---

## Step 6 — Test Locally with Stripe CLI (Recommended)

The Stripe CLI forwards real Stripe webhook events to your local server.
This is essential for testing the payment flow end-to-end.

### Install Stripe CLI

```bash
# On Ubuntu/Debian
curl -s https://packages.stripe.dev/api/security/keypair/stripe-cli-gpg/public | \
  gpg --dearmor | sudo tee /usr/share/keyrings/stripe.gpg > /dev/null

echo "deb [signed-by=/usr/share/keyrings/stripe.gpg] \
  https://packages.stripe.dev/stripe-cli-debian-local stable main" | \
  sudo tee /etc/apt/sources.list.d/stripe.list

sudo apt update && sudo apt install stripe
```

### Log in to Stripe CLI

```bash
stripe login
# This opens a browser — authorize with your Stripe account
```

### Forward webhooks to your local server

```bash
# Start this in a separate terminal while your Rails server is running
stripe listen --forward-to localhost:3001/api/v1/webhooks/stripe
```

The CLI will print a webhook signing secret like:
```
> Ready! Your webhook signing secret is whsec_test_xxxxxxxxxxxx
```

Use this as your `webhook_secret` in credentials for local development.

---

## Step 7 — Verify the Integration

1. Start the Rails server:
   ```bash
   cd ~/personal-projects/marketplace
   bin/rails s -p 3001
   ```

2. Start the React frontend:
   ```bash
   cd ~/personal-projects/marketplace/frontend
   npm run dev
   ```

3. Start the Stripe CLI webhook forwarder (separate terminal):
   ```bash
   stripe listen --forward-to localhost:3001/api/v1/webhooks/stripe
   ```

4. Open http://localhost:5173 in your browser

5. Register as a customer, add a product to your cart, go through checkout

6. On the payment page, use Stripe test cards:

   | Card Number | Scenario |
   |---|---|
   | `4242 4242 4242 4242` | Payment succeeds |
   | `4000 0000 0000 9995` | Payment fails (insufficient funds) |
   | `4000 0025 0000 3155` | Requires 3D Secure authentication |

   - Expiry: any future date (e.g. `12/34`)
   - CVC: any 3 digits (e.g. `123`)
   - ZIP: any 5 digits (e.g. `12345`)

7. After a successful payment, check:
   - Order status changes to `confirmed` in your app
   - Stripe Dashboard → Payments shows the test charge
   - Stripe CLI terminal shows the webhook events received

---

## Step 8 — Verify Keys Are Loaded

You can verify the Stripe configuration is loaded correctly:

```bash
cd ~/personal-projects/marketplace
bin/rails console

# In the console:
StripeConfig.configured?        # Should return true
Stripe.api_key.start_with?('sk_test_')  # Should return true
StripeConfig.publishable_key.start_with?('pk_test_')  # Should return true
```

---

## Important Security Rules

| Rule | Why |
|---|---|
| Never commit `sk_test_` or `sk_live_` keys | Exposed keys = stolen money |
| Never put keys in React/frontend code | Frontend code is visible to everyone |
| Only the publishable key (`pk_test_`) goes to the frontend | It cannot initiate charges |
| Never use `sk_live_` keys until the app is fully deployed and reviewed | Avoid accidental real charges |
| Always verify webhook signatures (Day 17) | Prevents fake payment confirmations |
| Never trust frontend payment success — only trust webhook confirmation | Day 17 handles this |

---

## Files Changed by This Integration

| File | Purpose |
|---|---|
| `Gemfile` | Added `stripe` gem |
| `config/initializers/stripe.rb` | Loads Stripe API key on boot |
| `app/lib/stripe_config.rb` | Helper to access publishable key and webhook secret |
| `app/services/payments/create_intent.rb` | Calls Stripe PaymentIntent API |
| `app/controllers/api/v1/payments_controller.rb` | Exposes publishable key and creates intents |
| `frontend/src/components/payments/StripePaymentForm.jsx` | Stripe Payment Element UI |
| `frontend/src/pages/customer/Payment.jsx` | Full payment flow page |

---

## What Happens in Test Mode

- No real money moves
- No bank account required
- Test cards are provided by Stripe specifically for testing
- All test charges appear in your Stripe Dashboard under Test mode
- You can refund, fail, and retry test payments freely

---

## Next Steps After Keys Are Set

Once your keys are added and the app boots with Stripe configured:

1. **Day 17** — Implement the webhook endpoint at `POST /api/v1/webhooks/stripe`
   to handle `payment_intent.succeeded` and confirm orders securely
2. **Day 18** — Stripe Connect vendor onboarding (verify India eligibility first)

---

*Keep this file updated as the integration evolves.*

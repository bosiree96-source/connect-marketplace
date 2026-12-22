# Backend foundation

Connect Marketplace uses Supabase (PostgreSQL + Auth) as its planned backend. The first migration is in `supabase/migrations/`.

## Set up Supabase

1. Create a Supabase project at https://supabase.com.
2. Open **Project Settings → API** and copy the Project URL and publishable/anon key.
3. In the project SQL Editor, run the migration file
   `supabase/migrations/20261222120000_marketplace_core.sql`.
4. Copy `.env.example` to `.env.local` and fill in:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
5. Never put a service-role key in browser code or commit secrets to Git.

## Data model

- `profiles`: customer identity linked to Supabase Auth.
- `stores`: one seller store per owner; new stores start pending.
- `products`: seller-owned catalogue with KES prices and stock.
- `delivery_addresses`: private buyer delivery details.
- `orders` and `order_items`: order snapshots and fulfilment records.
- `reviews`: 1–5 ratings; inserts are limited to buyers with delivered orders containing the product.

Row Level Security is enabled on every application table. Public visitors can see active stores, published products, and product reviews. Buyers can see their own profile, addresses, and orders. Sellers can manage products belonging to their own active store.

## Important unfinished server-side work

This is a database foundation, not a complete checkout or payment system.

- Store approval and suspension need an admin-only server workflow.
- Checkout must calculate product prices and totals on the server, lock/decrement stock safely, and create order snapshots.
- M-Pesa integration must initiate payments server-side and verify callbacks/signatures before marking an order paid.
- Delivery status changes must be restricted to authorized fulfilment/admin users.
- Review eligibility is enforced by RLS against delivered orders.

Do not collect real customer payment or delivery data until authentication, checkout, payment verification, and operational access controls are implemented and tested.

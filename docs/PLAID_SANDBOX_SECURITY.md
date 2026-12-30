# Plaid Sandbox setup and security

This integration is deliberately locked to Plaid Sandbox. It cannot call Plaid Production.

## Required Supabase Edge Function secrets

Set these only in the Supabase project used for development/Sandbox:

- `PLAID_ENV=sandbox`
- `PLAID_CLIENT_ID` — Plaid Dashboard Sandbox credentials
- `PLAID_SECRET` — Plaid Dashboard Sandbox secret
- `PLAID_TOKEN_ENCRYPTION_KEY` — 32 random bytes encoded as 64 hexadecimal characters

Generate the encryption key locally with:

```sh
openssl rand -hex 32
```

Set secrets using the Supabase CLI or Dashboard Edge Function secrets. Never commit values to Git, put them in the iPad app, or share them in chat.

## Database

Apply `supabase/migrations/20261230000100_plaid_sandbox_security.sql` to the development Supabase project. The table has RLS enabled and no anon/authenticated grants. The Edge Function uses the service role only after validating the caller's Supabase access token with Auth.

## API actions

POST to `/functions/v1/plaid-integration` with the user's Supabase bearer token:

- `{"action":"link_token"}`
- `{"action":"exchange","public_token":"...","institution":{"institution_id":"...","name":"..."}}`
- `{"action":"accounts","item_id":"..."}`
- `{"action":"transactions","item_id":"..."}`
- `{"action":"disconnect","item_id":"..."}`

The access token is encrypted with AES-256-GCM before storage and decrypted only in the Edge Function. Account and transaction responses are returned to the authenticated caller and are not persisted in this first Sandbox slice.

## Important current scope

- This is backend Sandbox groundwork, not a completed native iPad Plaid Link user flow.
- Add the Plaid iOS Link SDK and connect its success callback to the `exchange` action before testing a bank connection in the app.
- No production credentials or bank accounts should be used.
- Do not switch `PLAID_ENV` to production; the function intentionally rejects any non-Sandbox value.
- Configure secrets and apply migrations manually in the correct development Supabase project. This repository change does not deploy functions or alter any live project.

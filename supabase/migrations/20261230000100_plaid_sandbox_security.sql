-- Plaid Sandbox connection storage. Financial credentials remain server-only.
create table if not exists public.plaid_connections (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  item_id text not null unique,
  access_token_ciphertext text not null,
  institution_id text,
  institution_name text,
  products text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, item_id)
);
alter table public.plaid_connections enable row level security;
revoke all on public.plaid_connections from anon, authenticated;
grant all on public.plaid_connections to service_role;
comment on table public.plaid_connections is 'Encrypted Plaid access tokens. Service-role only; never readable from clients.';

create index if not exists plaid_connections_user_id_idx on public.plaid_connections(user_id);

-- Prevent accidental exposure if future grants are added.
create policy "deny client access to plaid connections"
  on public.plaid_connections for all
  to anon, authenticated
  using (false) with check (false);

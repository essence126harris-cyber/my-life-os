-- Kroger customer OAuth storage. Tokens and pending PKCE state are service-role only.
create table if not exists public.kroger_connections (
  user_id uuid primary key references auth.users(id) on delete cascade,
  access_token_ciphertext text not null,
  refresh_token_ciphertext text not null,
  expires_at timestamptz not null,
  scopes text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.kroger_connections enable row level security;
revoke all on public.kroger_connections from anon, authenticated;
grant all on public.kroger_connections to service_role;

create table if not exists public.kroger_oauth_states (
  state_hash text primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  verifier_ciphertext text not null,
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);
alter table public.kroger_oauth_states enable row level security;
revoke all on public.kroger_oauth_states from anon, authenticated;
grant all on public.kroger_oauth_states to service_role;

create index if not exists kroger_oauth_states_expires_at_idx
  on public.kroger_oauth_states(expires_at);

-- My Life OS native workspace persistence (development-first).
-- Apply only to a separate Supabase development project until cutover is explicitly approved.

create table if not exists public.workspaces (
    user_id uuid primary key references auth.users (id) on delete cascade,
    data jsonb not null default '{}'::jsonb,
    revision bigint not null default 1 check (revision > 0),
    updated_at timestamptz not null default now(),
    constraint workspaces_data_must_be_object check (jsonb_typeof(data) = 'object')
);

alter table public.workspaces enable row level security;

drop policy if exists "workspace owner can read" on public.workspaces;
create policy "workspace owner can read"
    on public.workspaces for select
    to authenticated
    using ((select auth.uid()) = user_id);

-- Clients may read their own row, but all writes go through the revision-checked RPC.
revoke all on table public.workspaces from anon, authenticated;
grant select on table public.workspaces to authenticated;

create or replace function public.save_workspace(
    p_data jsonb,
    p_expected_revision bigint
)
returns table (
    saved_data jsonb,
    saved_revision bigint,
    saved_updated_at timestamptz
)
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
    v_user_id uuid := auth.uid();
    v_row public.workspaces%rowtype;
begin
    if v_user_id is null then
        raise exception 'Authentication required' using errcode = '28000';
    end if;

    if p_data is null or jsonb_typeof(p_data) <> 'object' then
        raise exception 'Workspace data must be a JSON object' using errcode = '22023';
    end if;

    if p_expected_revision is null or p_expected_revision < 0 then
        raise exception 'Expected revision must be zero or greater' using errcode = '22023';
    end if;

    if p_expected_revision = 0 then
        insert into public.workspaces (user_id, data, revision, updated_at)
        values (v_user_id, p_data, 1, now())
        on conflict (user_id) do nothing
        returning * into v_row;
    else
        update public.workspaces
           set data = p_data,
               revision = revision + 1,
               updated_at = now()
         where user_id = v_user_id
           and revision = p_expected_revision
        returning * into v_row;
    end if;

    if not found then
        raise exception 'Workspace revision conflict; reload before saving'
            using errcode = '40001';
    end if;

    return query select v_row.data, v_row.revision, v_row.updated_at;
end;
$$;

revoke all on function public.save_workspace(jsonb, bigint) from public, anon;
grant execute on function public.save_workspace(jsonb, bigint) to authenticated;

comment on table public.workspaces is
    'Per-user My Life OS workspace JSON. Read own row; write through save_workspace only.';
comment on function public.save_workspace(jsonb, bigint) is
    'Atomically saves the authenticated user workspace only when expected revision matches. Use expected revision 0 for first insert.';

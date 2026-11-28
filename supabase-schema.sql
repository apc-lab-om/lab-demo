-- LabDesk: Supabase starter schema
-- Run this in Supabase Dashboard > SQL Editor.
-- IMPORTANT: This starter stores the current app state as one JSON document.
-- It is suitable for testing with non-sensitive/demo data only.
-- It is NOT a production security model for patient or confidential staff data.

create table if not exists public.labdesk_state (
  id text primary key check (id = 'main'),
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);

alter table public.labdesk_state enable row level security;

-- Any authenticated LabDesk account can read and update the shared demo state.
-- This makes multi-user testing possible, but does not enforce admin/staff
-- permissions inside the JSON document. Replace with normalized tables and
-- table-specific RLS before entering confidential or operational data.
create policy "Authenticated users can read LabDesk state"
on public.labdesk_state for select
to authenticated
using (true);

create policy "Authenticated users can create LabDesk state"
on public.labdesk_state for insert
to authenticated
with check (true);

create policy "Authenticated users can update LabDesk state"
on public.labdesk_state for update
to authenticated
using (true)
with check (true);

grant select, insert, update on public.labdesk_state to authenticated;

-- Seed the single shared row.
insert into public.labdesk_state (id, payload)
values ('main', '{}'::jsonb)
on conflict (id) do nothing;

-- Optional profile table for mapping Supabase Auth users to LabDesk roles.
create table if not exists public.labdesk_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  username text unique not null,
  role text not null check (role in ('admin', 'staff')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.labdesk_profiles enable row level security;

-- Users can read their own profile. Admin profile management should be
-- implemented with a trusted server-side function, not a browser-side role edit.
create policy "Users can read their own LabDesk profile"
on public.labdesk_profiles for select
to authenticated
using (auth.uid() = user_id);

grant select on public.labdesk_profiles to authenticated;

-- Sugar Tracker schema.
-- Paste into Supabase Dashboard → SQL Editor → New query → Run.
-- Safe to re-run: every create is guarded with IF NOT EXISTS where possible,
-- but the policies / trigger block will error on re-run. Drop them first if
-- iterating (see bottom of file for teardown helpers).

-- ─────────────────────────────────────────────────────────────
-- Tables
-- ─────────────────────────────────────────────────────────────

create table if not exists public.profiles (
  user_id    uuid primary key references auth.users on delete cascade,
  goal       int  not null default 25,
  palette    text not null default 'clinical',
  updated_at timestamptz not null default now()
);

create table if not exists public.entries (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users on delete cascade,
  logged_at   timestamptz not null default now(),
  qty         numeric not null default 1,
  food_name   text not null,
  category    text,
  serving     text,
  natural_g   numeric not null,
  added_g     numeric not null,
  source      text not null check (source in ('builtin','manual')),
  source_ref  text
);

create index if not exists entries_user_logged_at_idx
  on public.entries (user_id, logged_at desc);

-- ─────────────────────────────────────────────────────────────
-- Row Level Security
-- Publishable key needs RLS on + at least one policy per table.
-- ─────────────────────────────────────────────────────────────

alter table public.profiles enable row level security;
alter table public.entries  enable row level security;

create policy "users manage own profile"
  on public.profiles for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "users manage own entries"
  on public.entries for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ─────────────────────────────────────────────────────────────
-- Auto-create a profile row on sign-up.
-- security definer lets the trigger insert despite RLS.
-- ─────────────────────────────────────────────────────────────

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (user_id) values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ─────────────────────────────────────────────────────────────
-- Teardown (uncomment + run if you need to start over):
-- ─────────────────────────────────────────────────────────────
-- drop trigger if exists on_auth_user_created on auth.users;
-- drop function if exists public.handle_new_user();
-- drop policy if exists "users manage own entries" on public.entries;
-- drop policy if exists "users manage own profile" on public.profiles;
-- drop table if exists public.entries;
-- drop table if exists public.profiles;

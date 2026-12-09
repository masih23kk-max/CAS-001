-- CASE 001 multiplayer schema for Supabase
-- Run in Supabase SQL Editor. Never put the service_role key in the browser.

create extension if not exists pgcrypto;

create table if not exists public.case_rooms (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null default 'قتل در عمارت آریا',
  status text not null default 'waiting' check (status in ('waiting','investigation','voting','finished')),
  announcement text not null default 'به پرونده محرمانه خوش آمدید.',
  created_at timestamptz not null default now()
);

create table if not exists public.case_players (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.case_rooms(id) on delete cascade,
  auth_user_id uuid not null references auth.users(id) on delete cascade,
  nickname text not null check (char_length(nickname) between 1 and 24),
  joined_at timestamptz not null default now(),
  unique(room_id, nickname),
  unique(room_id, auth_user_id)
);

create table if not exists public.case_clues (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.case_rooms(id) on delete cascade,
  clue_no int not null check (clue_no between 1 and 20),
  title text not null,
  body text not null,
  is_released boolean not null default false,
  released_at timestamptz,
  unique(room_id, clue_no)
);

create table if not exists public.case_votes (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.case_rooms(id) on delete cascade,
  player_id uuid not null references public.case_players(id) on delete cascade,
  suspect text not null,
  reasoning text not null check (char_length(reasoning) between 1 and 2000),
  submitted_at timestamptz not null default now(),
  unique(room_id, player_id)
);

create index if not exists case_players_room_idx on public.case_players(room_id);
create index if not exists case_clues_room_idx on public.case_clues(room_id, clue_no);
create index if not exists case_votes_room_idx on public.case_votes(room_id);

alter table public.case_rooms enable row level security;
alter table public.case_players enable row level security;
alter table public.case_clues enable row level security;
alter table public.case_votes enable row level security;

-- Public room data is readable; writes are deliberately restricted.
drop policy if exists "rooms are readable" on public.case_rooms;
create policy "rooms are readable" on public.case_rooms for select to anon, authenticated using (true);

drop policy if exists "players are readable" on public.case_players;
create policy "players are readable" on public.case_players for select to anon, authenticated using (true);
drop policy if exists "players can join" on public.case_players;
create policy "authenticated players can join" on public.case_players for insert to authenticated with check (auth_user_id = auth.uid());

drop policy if exists "released clues are readable" on public.case_clues;
create policy "released clues are readable" on public.case_clues for select to anon, authenticated using (is_released = true or (auth.jwt() -> 'app_metadata' ->> 'role') = 'case_admin');
drop policy if exists "admins manage clues" on public.case_clues;
create policy "admins manage clues" on public.case_clues for all to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'case_admin') with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'case_admin');

drop policy if exists "votes readable by admins" on public.case_votes;
create policy "votes readable by admins" on public.case_votes for select to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'case_admin');
drop policy if exists "players submit votes" on public.case_votes;
create policy "players submit own vote" on public.case_votes for insert to authenticated with check (exists (select 1 from public.case_players p where p.id = player_id and p.room_id = case_votes.room_id and p.auth_user_id = auth.uid()));
drop policy if exists "admins manage votes" on public.case_votes;
create policy "admins manage votes" on public.case_votes for all to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'case_admin') with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'case_admin');

drop policy if exists "admins update rooms" on public.case_rooms;
create policy "admins update rooms" on public.case_rooms for update to authenticated using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'case_admin') with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'case_admin');

-- Realtime: enable these tables in Supabase Dashboard > Database > Publications > supabase_realtime.

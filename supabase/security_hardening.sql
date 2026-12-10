-- CASE 001 security hardening
-- Run once in Supabase SQL Editor after schema.sql and quick_setup.sql.
-- This migration prevents votes outside the voting phase and limits public
-- access to player identity fields (auth_user_id is never exposed by the Data API).

create or replace function public.case_enforce_vote_rules()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  if not exists (
    select 1
    from public.case_rooms r
    where r.id = new.room_id
      and r.status = 'voting'
  ) then
    raise exception 'رأی‌گیری فعال نیست؛ ثبت اتهام امکان‌پذیر نیست.'
      using errcode = 'check_violation';
  end if;

  if new.suspect not in (
    'کیان فرهمند',
    'نازنین راد',
    'امیر شریفی',
    'مهتاب نوری',
    'سامان وثوق'
  ) then
    raise exception 'مظنون انتخاب‌شده معتبر نیست.'
      using errcode = 'check_violation';
  end if;

  return new;
end;
$$;

drop trigger if exists case_votes_phase_guard on public.case_votes;
create trigger case_votes_phase_guard
before insert on public.case_votes
for each row execute function public.case_enforce_vote_rules();

-- Do not expose Supabase Auth user IDs through the public player listing.
revoke select on public.case_players from anon, authenticated;
grant select (id, room_id, nickname, joined_at)
on public.case_players to anon, authenticated;

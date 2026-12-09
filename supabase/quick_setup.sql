-- CASE 001: تکمیل راه‌اندازی اتاق و Realtime
-- این فایل را بعد از schema.sql در Supabase SQL Editor اجرا کن.

insert into public.case_rooms (code, title, status, announcement)
values ('ARIA001', 'قتل در عمارت آریا', 'waiting', 'به پرونده محرمانه خوش آمدید.')
on conflict (code) do nothing;

-- دسترسی‌های لازم برای Data API؛ سیاست‌های RLS همچنان اعمال می‌شوند.
grant usage on schema public to anon, authenticated;
grant select on public.case_rooms to anon, authenticated;
grant select on public.case_players to anon, authenticated;
grant insert on public.case_players to authenticated;
grant select on public.case_clues to anon, authenticated;
grant select, insert on public.case_votes to authenticated;
grant update on public.case_rooms, public.case_clues to authenticated;
grant delete on public.case_votes to authenticated;

-- افزودن جدول‌ها به Realtime، بدون خطا در اجرای مجدد.
do $$
begin
  alter publication supabase_realtime add table public.case_rooms;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.case_players;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.case_clues;
exception when duplicate_object then null;
end $$;
do $$
begin
  alter publication supabase_realtime add table public.case_votes;
exception when duplicate_object then null;
end $$;

-- CASE 001: seed the four opening clues
-- Run once in Supabase SQL Editor after schema.sql and quick_setup.sql.

insert into public.case_clues (room_id, clue_no, title, body, is_released)
select r.id, v.clue_no, v.title, v.body, false
from public.case_rooms r
cross join (
  values
    (1, 'گزارش صحنه جرم', 'پنجره اتاق مطالعه از داخل قفل بوده است. ساعت رومیزی روی ۲۳:۱۷ متوقف شده؛ زمان مرگ هنوز قطعی نیست.'),
    (2, 'پیام حذف‌شده', 'در تلفن مقتول پیش‌نمایش پیامی باقی مانده: «اگر امشب حقیقت را بگویی، همه‌چیز تمام می‌شود.» فرستنده مشخص نیست.'),
    (3, 'دفتر حساب‌ها', 'در دفتر مالی، انتقال مبلغ بزرگی به شرکتی ثبت شده که ارتباط آن با یکی از حاضران هنوز روشن نیست.'),
    (4, 'شهادت خدمتکار', 'مهتاب می‌گوید صدای مشاجره شنیده، اما زمان آن را به خاطر نمی‌آورد.')
) as v(clue_no, title, body)
where r.code = 'ARIA001'
on conflict (room_id, clue_no) do nothing;

-- Verify: should return exactly four rows.
select clue_no, title, is_released
from public.case_clues
where room_id = (select id from public.case_rooms where code = 'ARIA001')
order by clue_no;

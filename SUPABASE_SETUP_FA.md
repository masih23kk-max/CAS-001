# راه‌اندازی چندنفره CASE 001

نسخه فعلی GitHub Pages فقط فرانت‌اند است؛ داده‌های localStorage بین گوشی‌ها مشترک نیستند. این پوشه طرح پایگاه داده امن برای اتصال Supabase را آماده می‌کند.

## ۱) ساخت پروژه
1. در https://supabase.com یک پروژه رایگان بساز.
2. از SQL Editor فایل `supabase/schema.sql` را اجرا کن.
3. در Project Settings > API مقدار Project URL و کلید **anon/publishable** را بردار.
4. کلید **service_role/secret** را هرگز در سایت، GitHub یا پیام گروه قرار نده.

## ۲) فعال‌سازی Realtime
در Database > Publications، جدول‌های `case_rooms`، `case_players`، `case_clues` و `case_votes` را به publication با نام `supabase_realtime` اضافه کن.

## ۳) مدیر
سیاست‌های SQL فقط کاربری را مدیر می‌شناسند که claim امن `app_metadata.role=case_admin` داشته باشد. این مقدار باید از سمت سرور/پنل مدیریت Supabase تنظیم شود؛ هرگز از `user_metadata` قابل ویرایش توسط کاربر استفاده نکن.

## وضعیت
- [x] ساخت مخزن عمومی و انتشار GitHub Pages
- [x] طراحی اولیه پرونده و رابط فارسی
- [x] آماده‌سازی طرح جداول و سیاست‌های RLS
- [ ] اتصال URL و anon key پروژه Supabase به فرانت‌اند
- [ ] پیاده‌سازی ورود بازیکن با Supabase Auth و همگام‌سازی Realtime
- [ ] ساخت ورود امن مدیر و کنترل مراحل
- [ ] تست چند دستگاه و آزمون بار

تا زمان انجام موارد بالا، نسخه را به‌عنوان بازی چندنفره زنده معرفی نکن.
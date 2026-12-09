-- CASE 001: grant administrator access to one existing Supabase Auth user.
-- First create the admin account in Supabase Dashboard > Authentication > Users.
-- Replace the email below with that exact account email, then run this script.
-- This runs in the trusted SQL Editor; never expose service_role keys in the browser.

DO $$
DECLARE
  admin_email text := 'REPLACE_WITH_ADMIN_EMAIL';
  affected_rows integer;
BEGIN
  IF admin_email = 'REPLACE_WITH_ADMIN_EMAIL' THEN
    RAISE EXCEPTION 'Edit admin_email and replace the placeholder before running this script.';
  END IF;

  UPDATE auth.users
  SET raw_app_meta_data =
    COALESCE(raw_app_meta_data, '{}'::jsonb)
    || jsonb_build_object('role', 'case_admin')
  WHERE lower(email) = lower(admin_email);

  GET DIAGNOSTICS affected_rows = ROW_COUNT;

  IF affected_rows <> 1 THEN
    RAISE EXCEPTION 'Expected exactly one Auth user for %, updated % rows.', admin_email, affected_rows;
  END IF;

  RAISE NOTICE 'Administrator role granted to %.', admin_email;
END $$;

-- Verification: should show role = case_admin for the selected email.
SELECT email, raw_app_meta_data ->> 'role' AS app_role
FROM auth.users
WHERE lower(email) = lower('REPLACE_WITH_ADMIN_EMAIL');

-- CRM TOOL — Optional Additive-Only Migration for Existing Harva CRM
-- Safe, idempotent, zero destructive operations, zero changes to existing rows.
-- NOTE: The Flutter app already works immediately on existing tables (`clients`, `deals`,
-- `deal_activities`, `deal_payments`) WITHOUT running this file. Run this only if you also
-- want exact per-deal reminder_time, confirmed_amount lock, external quote ref, and synced
-- company/reminder preferences stored in cloud across multiple devices.

begin;

-- 1. Additive deal columns for per-deal time reminders, confirmed lock, and non-URL quote refs
alter table public.deals
  add column if not exists reminder_time text
    check (reminder_time is null or reminder_time ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  add column if not exists external_quote_ref text
    check (char_length(external_quote_ref) <= 2048),
  add column if not exists confirmed_amount numeric(12,2)
    check (confirmed_amount is null or (confirmed_amount >= 0 and confirmed_amount <= 9999999999.99)),
  add column if not exists amount_locked boolean not null default false;

grant insert (reminder_time, external_quote_ref, confirmed_amount, amount_locked),
  update (reminder_time, external_quote_ref, confirmed_amount, amount_locked)
  on public.deals to authenticated;

-- 2. Additive shared settings table for company branding & reminder schedules
create table if not exists public.crm_app_settings (
  id text primary key,
  payload jsonb not null default '{}',
  updated_at timestamptz not null default now()
);

alter table public.crm_app_settings enable row level security;
revoke all on table public.crm_app_settings from public, anon, authenticated;
grant select, insert (id, payload), update (id, payload) on table public.crm_app_settings to authenticated;

drop policy if exists harva_partner on public.crm_app_settings;
create policy harva_partner on public.crm_app_settings for all to authenticated
  using ((select auth.uid()) is not null and coalesce((select auth.jwt() ->> 'is_anonymous'), 'false') = 'false')
  with check ((select auth.uid()) is not null and coalesce((select auth.jwt() ->> 'is_anonymous'), 'false') = 'false');

drop trigger if exists harva_touch on public.crm_app_settings;
create trigger harva_touch before update on public.crm_app_settings
  for each row execute function public.crm_touch_updated_at();

commit;

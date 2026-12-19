-- CRM TOOL — Public Multi-Tenant Supabase PostgreSQL Schema
-- Idempotent, RLS-enforced on every table, safe for Google Play Store SaaS deployment.

begin;

create extension if not exists pgcrypto;

-- 1. Workspaces (one per business owner / team)
create table if not exists public.workspaces (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  company_name text not null default 'CRM TOOL' check (char_length(btrim(company_name)) between 1 and 160),
  business_phone text check (char_length(business_phone) <= 40),
  business_address text check (char_length(business_address) <= 1000),
  gstin text check (gstin is null or gstin ~ '^[0-9]{2}[A-Z0-9]{13}$'),
  bank_upi_details text check (char_length(bank_upi_details) <= 1000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Workspace membership (supports single-owner and future team members cleanly)
create table if not exists public.workspace_members (
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'owner' check (role in ('owner', 'member')),
  created_at timestamptz not null default now(),
  primary key (workspace_id, user_id)
);

-- 3. Clients
create table if not exists public.clients (
  id uuid primary key,
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  name text not null check (char_length(btrim(name)) between 1 and 160),
  phone text not null check (char_length(btrim(phone)) between 7 and 24),
  locality text check (char_length(locality) <= 500),
  company_name text check (char_length(company_name) <= 160),
  gstin text check (gstin is null or gstin ~ '^[0-9]{2}[A-Z0-9]{13}$'),
  is_deleted boolean not null default false,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 4. Deals (Locked 6-Stage Client Follow-Up Flow)
create table if not exists public.deals (
  id uuid primary key,
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  client_id uuid not null references public.clients(id) on delete cascade,
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  work_title text not null check (char_length(btrim(work_title)) between 1 and 180),
  stage text not null default 'New Inquiry'
    check (stage in ('New Inquiry', 'Site Visited & RFQ', 'Quotation Sent', 'Confirmed / Working', 'Completed', 'Lost')),
  quoted_amount_paise bigint not null default 0 check (quoted_amount_paise between 0 and 999999999999),
  confirmed_amount_paise bigint not null default 0 check (confirmed_amount_paise between 0 and 999999999999),
  amount_locked boolean not null default false,
  received_amount_paise bigint not null default 0 check (received_amount_paise between 0 and 999999999999),
  external_quote_ref text check (char_length(external_quote_ref) <= 2048),
  notes text check (char_length(notes) <= 8000),
  lost_reason text check (char_length(lost_reason) <= 500),
  next_followup_date date,
  reminder_time text check (reminder_time is null or reminder_time ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  is_deleted boolean not null default false,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint completed_deal_settled check (
    stage <> 'Completed'
    or received_amount_paise >= case when confirmed_amount_paise > 0 then confirmed_amount_paise else quoted_amount_paise end
  ),
  constraint lost_deal_has_reason check (stage <> 'Lost' or (lost_reason is not null and char_length(btrim(lost_reason)) > 0))
);

-- 5. Deal Activities (timeline notes, follow-up completions, stage transitions)
create table if not exists public.deal_activities (
  id uuid primary key,
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  deal_id uuid not null references public.deals(id) on delete cascade,
  activity_type text not null check (char_length(btrim(activity_type)) between 1 and 80),
  note text not null check (char_length(btrim(note)) between 1 and 4000),
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

-- 6. Deal Payments (UPI / Bank Transfer / Cash receipts)
create table if not exists public.deal_payments (
  id uuid primary key,
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  deal_id uuid not null references public.deals(id) on delete cascade,
  amount_paise bigint not null check (amount_paise > 0 and amount_paise <= 999999999999),
  payment_mode text not null check (payment_mode in ('UPI', 'Bank Transfer', 'Cash')),
  payment_date date not null,
  reference_note text check (char_length(reference_note) <= 500),
  receipt_number text not null check (char_length(btrim(receipt_number)) between 1 and 100),
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (workspace_id, receipt_number)
);

-- 7. User Preferences (per-user theme, compact view, 3x daily reminder slots)
create table if not exists public.user_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  theme_mode text not null default 'system' check (theme_mode in ('light', 'dark', 'system')),
  compact_mode boolean not null default false,
  reminders_enabled boolean not null default true,
  morning_time text not null default '09:00' check (morning_time ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  afternoon_time text not null default '14:00' check (afternoon_time ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  evening_time text not null default '18:00' check (evening_time ~ '^([01][0-9]|2[0-3]):[0-5][0-9]$'),
  morning_enabled boolean not null default true,
  afternoon_enabled boolean not null default true,
  evening_enabled boolean not null default true,
  onboarding_completed boolean not null default false,
  updated_at timestamptz not null default now()
);

-- Indexes
create index if not exists workspace_members_user_idx on public.workspace_members(user_id);
create unique index if not exists clients_workspace_phone_idx on public.clients(workspace_id, phone) where not is_deleted;
create index if not exists clients_workspace_idx on public.clients(workspace_id);
create index if not exists deals_workspace_stage_idx on public.deals(workspace_id, stage);
create index if not exists deals_workspace_followup_idx on public.deals(workspace_id, next_followup_date);
create index if not exists deals_client_idx on public.deals(client_id);
create index if not exists deal_activities_deal_idx on public.deal_activities(deal_id, created_at desc);
create index if not exists deal_payments_deal_idx on public.deal_payments(deal_id, payment_date desc);

-- Triggers: monotonic updated_at + clear follow-up on Completed/Lost
create or replace function public.crm_touch_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' then
    new.updated_at := greatest(clock_timestamp(), old.updated_at + interval '1 microsecond');
  else
    new.updated_at := coalesce(new.updated_at, clock_timestamp());
  end if;
  if tg_table_name = 'deals' and new.stage in ('Completed', 'Lost') then
    new.next_followup_date := null;
    new.reminder_time := null;
  end if;
  return new;
end;
$$;
revoke all on function public.crm_touch_updated_at() from public, anon, authenticated;

drop trigger if exists workspaces_touch on public.workspaces;
create trigger workspaces_touch before update on public.workspaces
  for each row execute function public.crm_touch_updated_at();

drop trigger if exists clients_touch on public.clients;
create trigger clients_touch before update on public.clients
  for each row execute function public.crm_touch_updated_at();

drop trigger if exists deals_touch on public.deals;
create trigger deals_touch before update on public.deals
  for each row execute function public.crm_touch_updated_at();

drop trigger if exists user_preferences_touch on public.user_preferences;
create trigger user_preferences_touch before update on public.user_preferences
  for each row execute function public.crm_touch_updated_at();

-- Trigger: auto-apply payment installment to deals.received_amount_paise
create or replace function public.crm_apply_payment()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  update public.deals
  set received_amount_paise = received_amount_paise + new.amount_paise
  where id = new.deal_id and workspace_id = new.workspace_id;
  return new;
end;
$$;
revoke all on function public.crm_apply_payment() from public, anon, authenticated;

drop trigger if exists crm_apply_payment_trg on public.deal_payments;
create trigger crm_apply_payment_trg after insert on public.deal_payments
  for each row execute function public.crm_apply_payment();

-- Security Helper: check non-anonymous workspace membership
create or replace function public.is_workspace_member(ws_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select auth.uid() is not null
    and coalesce(auth.jwt() ->> 'is_anonymous', 'false') = 'false'
    and exists (
      select 1 from public.workspace_members wm
      where wm.workspace_id = ws_id and wm.user_id = auth.uid()
    );
$$;
revoke all on function public.is_workspace_member(uuid) from public, anon;
grant execute on function public.is_workspace_member(uuid) to authenticated;

-- Enable strict Row Level Security on ALL tables
do $$
declare t text;
begin
  foreach t in array array['workspaces','workspace_members','clients','deals','deal_activities','deal_payments','user_preferences'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from public, anon', t);
    execute format('grant select, insert, update, delete on table public.%I to authenticated', t);
  end loop;
end $$;

-- RLS Policies
drop policy if exists workspaces_select on public.workspaces;
create policy workspaces_select on public.workspaces for select to authenticated
  using (public.is_workspace_member(id));

drop policy if exists workspaces_insert on public.workspaces;
create policy workspaces_insert on public.workspaces for insert to authenticated
  with check (owner_id = (select auth.uid()) and coalesce((select auth.jwt() ->> 'is_anonymous'), 'false') = 'false');

drop policy if exists workspaces_update on public.workspaces;
create policy workspaces_update on public.workspaces for update to authenticated
  using (public.is_workspace_member(id))
  with check (public.is_workspace_member(id));

drop policy if exists workspaces_delete on public.workspaces;
create policy workspaces_delete on public.workspaces for delete to authenticated
  using (owner_id = (select auth.uid()));

drop policy if exists wm_select on public.workspace_members;
create policy wm_select on public.workspace_members for select to authenticated
  using (user_id = (select auth.uid()) or public.is_workspace_member(workspace_id));

drop policy if exists wm_insert on public.workspace_members;
create policy wm_insert on public.workspace_members for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and exists (select 1 from public.workspaces w where w.id = workspace_id and w.owner_id = (select auth.uid()))
  );

drop policy if exists wm_delete on public.workspace_members;
create policy wm_delete on public.workspace_members for delete to authenticated
  using (user_id = (select auth.uid()));

do $$
declare t text;
begin
  foreach t in array array['clients','deals','deal_activities','deal_payments'] loop
    execute format('drop policy if exists tenant_all on public.%I', t);
    execute format(
      'create policy tenant_all on public.%I for all to authenticated using (public.is_workspace_member(workspace_id)) with check (public.is_workspace_member(workspace_id))',
      t
    );
  end loop;
end $$;

drop policy if exists prefs_all on public.user_preferences;
create policy prefs_all on public.user_preferences for all to authenticated
  using (user_id = (select auth.uid()) and public.is_workspace_member(workspace_id))
  with check (user_id = (select auth.uid()) and public.is_workspace_member(workspace_id));

-- Idempotent Workspace Bootstrap RPC (safe on first signup or first sign-in)
create or replace function public.bootstrap_workspace(
  p_company_name text default 'CRM TOOL',
  p_business_phone text default null
)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
  v_ws uuid;
  v_name text := coalesce(nullif(btrim(p_company_name), ''), 'CRM TOOL');
begin
  if v_uid is null or coalesce(auth.jwt() ->> 'is_anonymous', 'false') = 'true' then
    raise exception 'Authentication required.' using errcode = '42501';
  end if;

  select workspace_id into v_ws from public.workspace_members where user_id = v_uid limit 1;
  if v_ws is not null then
    return v_ws;
  end if;

  insert into public.workspaces (owner_id, company_name, business_phone)
  values (v_uid, left(v_name, 160), nullif(btrim(coalesce(p_business_phone, '')), ''))
  returning id into v_ws;

  insert into public.workspace_members (workspace_id, user_id, role)
  values (v_ws, v_uid, 'owner')
  on conflict do nothing;

  insert into public.user_preferences (user_id, workspace_id)
  values (v_uid, v_ws)
  on conflict (user_id) do nothing;

  return v_ws;
end;
$$;
revoke all on function public.bootstrap_workspace(text, text) from public, anon;
grant execute on function public.bootstrap_workspace(text, text) to authenticated;

-- Automatic workspace creation trigger on auth.users signup
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_ws uuid;
  v_name text := coalesce(nullif(btrim(new.raw_user_meta_data ->> 'company_name'), ''), 'CRM TOOL');
begin
  if coalesce(new.is_anonymous, false) then
    return new;
  end if;

  insert into public.workspaces (owner_id, company_name)
  values (new.id, left(v_name, 160))
  returning id into v_ws;

  insert into public.workspace_members (workspace_id, user_id, role)
  values (v_ws, new.id, 'owner')
  on conflict do nothing;

  insert into public.user_preferences (user_id, workspace_id)
  values (new.id, v_ws)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Mandatory Google Play Store Account Deletion RPC
create or replace function public.delete_my_account()
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null or coalesce(auth.jwt() ->> 'is_anonymous', 'false') = 'true' then
    raise exception 'Authentication required.' using errcode = '42501';
  end if;

  delete from public.workspaces where owner_id = v_uid;
  delete from public.workspace_members where user_id = v_uid;
  delete from auth.users where id = v_uid;
end;
$$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

commit;

-- VISION X security hardening migration
-- Apply in the Supabase SQL Editor before deploying the matching frontend branch.
-- Manager access requires the JWT app_metadata claim: {"role":"manager"}.
-- Assign this claim only through a trusted Supabase Admin/server-side process.

begin;

-- Remove the permissive policies shipped by the original schema.
drop policy if exists "allow_all_appointments" on public.appointments;
drop policy if exists "allow_all_customers" on public.customers;
drop policy if exists "allow_all_stocks" on public.stocks;
drop policy if exists "allow_all_products" on public.products;
drop policy if exists "Allow all access on sales" on public.sales;
drop policy if exists "Allow all access on expenses" on public.expenses;

-- Revoke broad anonymous table privileges. Public visitors may only create
-- appointment requests and read the public product catalogue.
revoke all on table public.appointments, public.customers, public.stocks,
  public.products, public.sales, public.expenses from anon;

grant insert on table public.appointments to anon;
grant select on table public.products to anon;

grant select, insert, update, delete on table public.appointments,
  public.customers, public.stocks, public.products, public.sales, public.expenses
  to authenticated;

-- RLS must remain enabled on every table.
alter table public.appointments enable row level security;
alter table public.customers enable row level security;
alter table public.stocks enable row level security;
alter table public.products enable row level security;
alter table public.sales enable row level security;
alter table public.expenses enable row level security;

-- Public appointment submission; only managers can read or administer appointments.
create policy "public_can_submit_appointments" on public.appointments
  for insert to anon with check (true);
create policy "manager_can_manage_appointments" on public.appointments
  for all to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager');

-- Customer records, inventory, sales, and expenses are manager-only.
create policy "manager_can_manage_customers" on public.customers
  for all to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager');
create policy "manager_can_manage_stocks" on public.stocks
  for all to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager');
create policy "public_can_read_products" on public.products
  for select to anon, authenticated using (true);
create policy "manager_can_manage_products" on public.products
  for all to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager');
create policy "manager_can_manage_sales" on public.sales
  for all to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager');
create policy "manager_can_manage_expenses" on public.expenses
  for all to authenticated
  using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager')
  with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'manager');

commit;

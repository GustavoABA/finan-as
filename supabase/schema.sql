begin;
create table public.finance_access (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.finance_access enable row level security;
revoke all on public.finance_access from anon, authenticated;
grant select on public.finance_access to authenticated;
create policy own_access on public.finance_access for select to authenticated using (user_id=(select auth.uid()));
create table public.finance_entries (
id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
description text not null check(length(trim(description)) between 1 and 200), amount_cents bigint not null check(amount_cents between 1 and 9999999999),
kind text not null check(kind in ('income','expense')), category text not null, person text not null check(person in ('Pessoa 1','Pessoa 2','Casa')),
due date not null, status text not null default 'pending' check(status in ('pending','done')), recurring_id uuid, created_at timestamptz not null default now());
create unique index finance_entry_recurring_month on public.finance_entries(user_id, recurring_id, (extract(year from due)), (extract(month from due))) where recurring_id is not null;
create index finance_entries_owner_due on public.finance_entries(user_id,due);
create table public.finance_rules (
id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
description text not null check(length(trim(description)) between 1 and 200), amount_cents bigint not null check(amount_cents between 1 and 9999999999),
kind text not null check(kind in ('income','expense')), category text not null, person text not null check(person in ('Pessoa 1','Pessoa 2','Casa')),
day smallint not null check(day between 1 and 31), start_date date not null, end_date date check(end_date >= start_date), created_at timestamptz not null default now());
create table public.finance_settings (user_id uuid primary key default auth.uid() references auth.users(id) on delete cascade, person1 text not null default 'Pessoa 1',person2 text not null default 'Pessoa 2');
do $$ declare t text; begin foreach t in array array['finance_entries','finance_rules','finance_settings'] loop
execute format('alter table public.%I enable row level security',t);
execute format('revoke all on public.%I from anon, authenticated',t);
execute format('grant select,insert,update,delete on public.%I to authenticated',t);
execute format('create policy authorized_owner on public.%I for all to authenticated using (user_id=(select auth.uid()) and exists(select 1 from public.finance_access a where a.user_id=(select auth.uid()))) with check (user_id=(select auth.uid()) and exists(select 1 from public.finance_access a where a.user_id=(select auth.uid())))',t);
end loop; end $$;
commit;
-- Após criar a conta de login, autorize o UUID dela:
-- insert into public.finance_access(user_id) values ('UUID-DO-USUARIO');

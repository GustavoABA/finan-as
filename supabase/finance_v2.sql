begin;
alter table public.finance_entries add column if not exists payment_method text not null default 'Não informado' check (payment_method in ('Não informado','Pix','Dinheiro','Débito','Crédito','Boleto','Transferência','Vale-alimentação','Outro')), add column if not exists expense_class text not null default 'Variável' check (expense_class in ('Fixa','Variável','Eventual')), add column if not exists installment_group uuid, add column if not exists installment_no smallint, add column if not exists installment_total smallint, add column if not exists notes text not null default '' check(length(notes)<=500);
alter table public.finance_entries add constraint finance_installments_valid check ((installment_group is null and installment_no is null and installment_total is null) or (installment_group is not null and installment_no is not null and installment_total is not null and installment_total between 2 and 60 and installment_no between 1 and installment_total));
create unique index finance_installment_unique on public.finance_entries(user_id,installment_group,installment_no) where installment_group is not null;
alter table public.finance_rules add column if not exists payment_method text not null default 'Não informado' check (payment_method in ('Não informado','Pix','Dinheiro','Débito','Crédito','Boleto','Transferência','Vale-alimentação','Outro')), add column if not exists expense_class text not null default 'Fixa' check (expense_class in ('Fixa','Variável','Eventual'));
create table public.finance_salary_plans (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 person text not null check(person in ('Pessoa 1','Pessoa 2')), effective_month date not null check(extract(day from effective_month)=1),
 amount_cents bigint not null check(amount_cents between 0 and 9999999999), day smallint not null check(day between 1 and 31), unique(user_id,person,effective_month));
create table public.finance_budgets (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 category text not null check(length(category) between 1 and 100), effective_month date not null check(extract(day from effective_month)=1),
 amount_cents bigint not null check(amount_cents between 0 and 9999999999), unique(user_id,category,effective_month));
create table public.finance_goals (
 id uuid primary key default gen_random_uuid(), user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 title text not null check(length(trim(title)) between 1 and 120), target_cents bigint not null check(target_cents between 1 and 9999999999),
 saved_cents bigint not null default 0 check(saved_cents between 0 and 9999999999), target_date date, kind text not null default 'Meta' check(kind in ('Meta','Reserva','Dívida')));
do $$ declare t text; begin foreach t in array array['finance_salary_plans','finance_budgets','finance_goals'] loop
 execute format('alter table public.%I enable row level security',t);
 execute format('revoke all on public.%I from public,anon,authenticated',t);
 execute format('grant select,insert,update,delete on public.%I to authenticated',t);
 execute format('create policy authorized_owner on public.%I for all to authenticated using (user_id=(select auth.uid()) and exists(select 1 from public.finance_access a where a.user_id=(select auth.uid()))) with check (user_id=(select auth.uid()) and exists(select 1 from public.finance_access a where a.user_id=(select auth.uid())))',t);
end loop; end $$;
commit;
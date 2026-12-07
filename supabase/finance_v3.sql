begin;
alter table public.finance_settings add column if not exists members jsonb, add column if not exists view_preferences jsonb not null default '{}'::jsonb, add column if not exists custom_categories jsonb not null default '[]'::jsonb;
alter table public.finance_settings add constraint finance_members_array check (members is null or (jsonb_typeof(members)='array' and jsonb_array_length(members)<=100));
alter table public.finance_settings add constraint finance_preferences_object check (jsonb_typeof(view_preferences)='object');
alter table public.finance_settings add constraint finance_categories_array check (jsonb_typeof(custom_categories)='array' and jsonb_array_length(custom_categories)<=100);
alter table public.finance_entries drop constraint finance_entries_person_check, add constraint finance_entries_person_check check(person in ('Pessoa 1','Pessoa 2','Casa') or person ~ '^p_[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
alter table public.finance_rules drop constraint finance_rules_person_check, add constraint finance_rules_person_check check(person in ('Pessoa 1','Pessoa 2','Casa') or person ~ '^p_[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
alter table public.finance_salary_plans drop constraint finance_salary_plans_person_check, add constraint finance_salary_plans_person_check check(person in ('Pessoa 1','Pessoa 2') or person ~ '^p_[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
commit;
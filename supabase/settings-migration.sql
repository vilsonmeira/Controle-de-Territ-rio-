begin;
create table if not exists public.territorio_settings (
  id int primary key default 1 check (id=1),
  congregation_name text not null default '',
  territory_servant text not null default 'Valdir Meira',
  updated_at timestamptz not null default now()
);
insert into public.territorio_settings(id,territory_servant) values(1,'Valdir Meira') on conflict(id) do nothing;
alter table public.territorio_settings enable row level security;
revoke all on public.territorio_settings from anon;
grant select,insert,update on public.territorio_settings to authenticated,service_role;
drop policy if exists territorio_settings_member on public.territorio_settings;
create policy territorio_settings_member on public.territorio_settings for all to authenticated
using (public.territorio_is_member()) with check (public.territorio_is_member());
alter table public.territorio_members drop constraint if exists territorio_members_role_check;
alter table public.territorio_members add constraint territorio_members_role_check
check (role in ('admin','servo_territorio','anciao','servo','publicador','pioneiro'));
create or replace function public.territorio_is_admin()
returns boolean language sql security definer set search_path=''
as $$ select exists (select 1 from public.territorio_members m where m.auth_user_id=(select auth.uid()) and m.active and m.role in ('admin','servo_territorio')); $$;
commit;

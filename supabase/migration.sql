begin;
create table if not exists public.territorio_members (
  id uuid primary key default gen_random_uuid(),
  auth_user_id uuid not null unique references auth.users(id) on delete cascade,
  display_name text not null,
  role text not null default 'publicador' check (role in ('admin','anciao','servo','publicador','pioneiro')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.territorio_leaders (
  id uuid primary key default gen_random_uuid(),
  name text not null, role text not null check (role in ('Ancião','Servo ministerial','Publicador','Pioneiro')),
  phone text, group_name text, active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.territorio_maps (
  id uuid primary key default gen_random_uuid(),
  number text not null, name text not null, blocks text, type text not null default 'Residencial',
  leader_id uuid references public.territorio_leaders(id) on delete set null,
  photo_path text, cloud_url text, notes text,
  status text not null default 'disponivel' check (status in ('disponivel','em_campo','concluido')),
  last_out timestamptz, last_return timestamptz,
  created_at timestamptz not null default now()
);
create table if not exists public.territorio_movements (
  id uuid primary key default gen_random_uuid(),
  map_id uuid not null references public.territorio_maps(id) on delete cascade,
  leader_id uuid references public.territorio_leaders(id) on delete set null,
  out_at timestamptz not null default now(), returned_at timestamptz, people text,
  created_at timestamptz not null default now()
);
insert into public.territorio_members (auth_user_id,display_name,role,active)
select id,'Vilson Souza Meira','admin',true from auth.users where email='vilsonmeira33@gmail.com'
on conflict (auth_user_id) do update set role='admin',active=true;

create or replace function public.territorio_is_member()
returns boolean language sql security definer set search_path=''
as $$ select exists (select 1 from public.territorio_members m where m.auth_user_id=(select auth.uid()) and m.active); $$;
create or replace function public.territorio_is_admin()
returns boolean language sql security definer set search_path=''
as $$ select exists (select 1 from public.territorio_members m where m.auth_user_id=(select auth.uid()) and m.active and m.role='admin'); $$;
revoke all on function public.territorio_is_member(), public.territorio_is_admin() from public, anon;
grant execute on function public.territorio_is_member(), public.territorio_is_admin() to authenticated, service_role;

do $$
declare t text;
begin
  foreach t in array array['territorio_members','territorio_leaders','territorio_maps','territorio_movements']
  loop
    execute format('alter table public.%I enable row level security',t);
    execute format('revoke all on public.%I from anon',t);
    execute format('grant select, insert, update, delete on public.%I to authenticated, service_role',t);
  end loop;
end $$;
drop policy if exists territorio_members_self on public.territorio_members;
create policy territorio_members_self on public.territorio_members for select to authenticated
using (auth_user_id=(select auth.uid()) or public.territorio_is_admin());
drop policy if exists territorio_members_admin on public.territorio_members;
create policy territorio_members_admin on public.territorio_members for all to authenticated
using (public.territorio_is_admin()) with check (public.territorio_is_admin());
do $$
declare t text;
begin
  foreach t in array array['territorio_leaders','territorio_maps','territorio_movements']
  loop
    execute format('drop policy if exists %I on public.%I',t||'_member_all',t);
    execute format('create policy %I on public.%I for all to authenticated using (public.territorio_is_member()) with check (public.territorio_is_member())',t||'_member_all',t);
  end loop;
end $$;

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('territorio-mapas','territorio-mapas',false,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=false;
drop policy if exists territorio_mapas_select on storage.objects;
create policy territorio_mapas_select on storage.objects for select to authenticated
using (bucket_id='territorio-mapas' and public.territorio_is_member());
drop policy if exists territorio_mapas_insert on storage.objects;
create policy territorio_mapas_insert on storage.objects for insert to authenticated
with check (bucket_id='territorio-mapas' and public.territorio_is_member());
drop policy if exists territorio_mapas_update on storage.objects;
create policy territorio_mapas_update on storage.objects for update to authenticated
using (bucket_id='territorio-mapas' and public.territorio_is_member())
with check (bucket_id='territorio-mapas' and public.territorio_is_member());
drop policy if exists territorio_mapas_delete on storage.objects;
create policy territorio_mapas_delete on storage.objects for delete to authenticated
using (bucket_id='territorio-mapas' and public.territorio_is_admin());
commit;

begin;
create table if not exists public.territorio_assignment_tokens (
  id uuid primary key default gen_random_uuid(),
  movement_id uuid not null references public.territorio_movements(id) on delete cascade,
  token_hash text not null unique,
  photo_signed_url text,
  expires_at timestamptz not null default (now()+interval '30 days'),
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);
alter table public.territorio_assignment_tokens enable row level security;
revoke all on public.territorio_assignment_tokens from anon;
grant select,insert,update,delete on public.territorio_assignment_tokens to authenticated,service_role;
drop policy if exists territorio_assignment_tokens_member on public.territorio_assignment_tokens;
create policy territorio_assignment_tokens_member on public.territorio_assignment_tokens for all to authenticated
using (public.territorio_is_member()) with check (public.territorio_is_member());

create or replace function public.territorio_assignment_by_token(p_token text)
returns jsonb language plpgsql security definer set search_path=''
as $$
declare v record;
begin
  select t.photo_signed_url,t.expires_at,mv.out_at,mv.returned_at,mv.people,
         mp.number,mp.name,mp.blocks,mp.type,mp.notes,mp.cloud_url,
         ld.name as leader_name,ld.role as leader_role,ld.group_name,
         st.congregation_name,st.territory_servant
  into v
  from public.territorio_assignment_tokens t
  join public.territorio_movements mv on mv.id=t.movement_id
  join public.territorio_maps mp on mp.id=mv.map_id
  left join public.territorio_leaders ld on ld.id=mv.leader_id
  left join public.territorio_settings st on st.id=1
  where t.token_hash=encode(extensions.digest(p_token,'sha256'),'hex')
    and t.revoked_at is null and t.expires_at>now();
  if not found then return jsonb_build_object('found',false); end if;
  return jsonb_build_object('found',true,'number',v.number,'name',v.name,'blocks',v.blocks,'type',v.type,
    'notes',v.notes,'cloud_url',v.cloud_url,'photo_signed_url',v.photo_signed_url,
    'leader_name',v.leader_name,'leader_role',v.leader_role,'group_name',v.group_name,
    'congregation_name',v.congregation_name,'territory_servant',v.territory_servant,
    'out_at',v.out_at,'returned_at',v.returned_at,'people',v.people,'expires_at',v.expires_at);
end $$;
revoke all on function public.territorio_assignment_by_token(text) from public;
grant execute on function public.territorio_assignment_by_token(text) to anon,authenticated,service_role;
commit;

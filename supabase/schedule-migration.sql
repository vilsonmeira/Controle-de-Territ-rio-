begin;
create table if not exists public.territorio_weekly_schedule (
  weekday int primary key check (weekday between 0 and 6),
  leader_id uuid references public.territorio_leaders(id) on delete set null,
  meeting_time text,
  meeting_place text,
  notes text,
  updated_at timestamptz not null default now()
);
insert into public.territorio_weekly_schedule(weekday) select generate_series(0,6) on conflict do nothing;
alter table public.territorio_weekly_schedule enable row level security;
revoke all on public.territorio_weekly_schedule from anon;
grant select,insert,update,delete on public.territorio_weekly_schedule to authenticated,service_role;
drop policy if exists territorio_weekly_schedule_member on public.territorio_weekly_schedule;
create policy territorio_weekly_schedule_member on public.territorio_weekly_schedule for all to authenticated
using (public.territorio_is_member()) with check (public.territorio_is_member());
commit;

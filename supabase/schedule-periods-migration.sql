begin;
alter table public.territorio_weekly_schedule add column if not exists period text not null default 'manha';
alter table public.territorio_weekly_schedule drop constraint if exists territorio_weekly_schedule_pkey;
insert into public.territorio_weekly_schedule(weekday,period)
select d,p from generate_series(0,6) d cross join (values('manha'),('tarde'),('noite')) as v(p)
where not exists (select 1 from public.territorio_weekly_schedule s where s.weekday=d and s.period=p);
alter table public.territorio_weekly_schedule drop constraint if exists territorio_weekly_schedule_period_check;
alter table public.territorio_weekly_schedule add constraint territorio_weekly_schedule_period_check check(period in ('manha','tarde','noite'));
alter table public.territorio_weekly_schedule add primary key(weekday,period);
commit;

-- Visits per campus poster code and day (gu1 to gu5 Georgetown, gw1 to gw5 GW), so we know which poster brings people,
-- not only which brings sign-ups. A count only: no address, no device, no cookie, nothing about the person.
-- Safe to run more than once. Server only: RLS on, no policies; the page counts through poster_visit(), which only the
-- server key may run.
create table if not exists public.poster_visits (
  code text not null check (code ~ '^(gu|gw)[1-5]$'),
  day date not null default (now() at time zone 'America/New_York')::date,
  visits integer not null default 0,
  primary key (code, day)
);
alter table public.poster_visits enable row level security;

create or replace function public.poster_visit(p_code text) returns void
language sql security definer set search_path = public as $$
  insert into public.poster_visits (code, day, visits)
  values (lower(p_code), (now() at time zone 'America/New_York')::date, 1)
  on conflict (code, day) do update set visits = public.poster_visits.visits + 1;
$$;
revoke all on function public.poster_visit(text) from public, anon, authenticated;
grant execute on function public.poster_visit(text) to service_role;

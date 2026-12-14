-- Shelf year: which year's shelf a record belongs to.
-- Everything on the shelf before 2026-12-14 (US Eastern) is the 2026 archive;
-- anything added from 2026-12-14 to the end of 2026 counts toward 2027; after that, the calendar year.
create or replace function public.shelf_year_for(ts timestamptz) returns integer
language sql immutable as $$
  select case
    when ts >= timestamptz '2026-12-14 00:00:00-05' and ts < timestamptz '2027-01-01 00:00:00-05' then 2027
    else extract(year from ts at time zone 'America/New_York')::integer
  end
$$;

alter table public.media add column if not exists shelf_year integer;
alter table public.media alter column shelf_year set default public.shelf_year_for(now());

-- Backfill once: finished records keep the year they were finished (2025 stays 2025);
-- everything else (reading, planned, set aside) is archived as 2026.
update public.media
set shelf_year = case
  when status = 'finished' and finished_at is not null then public.shelf_year_for(finished_at)
  else 2026
end
where shelf_year is null and type <> 'writing';

notify pgrst, 'reload schema';

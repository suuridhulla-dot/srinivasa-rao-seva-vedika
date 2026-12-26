-- Run once in Supabase SQL Editor for no-login public complaints.
alter table public.help_requests alter column user_id drop not null;
alter table public.help_requests add column if not exists area_name text;
alter table public.help_requests add column if not exists street_name text;

drop policy if exists "Public can submit complaints" on public.help_requests;
create policy "Public can submit complaints"
on public.help_requests for insert to anon, authenticated
with check (
 length(trim(full_name)) > 0 and
 length(trim(phone)) = 10 and
 length(trim(area_name)) > 0 and
 length(trim(street_name)) > 0 and
 length(trim(details)) > 0
);

drop policy if exists "Public can read published announcements" on public.announcements;
create policy "Public can read published announcements"
on public.announcements for select to anon, authenticated
using (published = true);

-- Ensure the public app's anonymous client has SQL permission to submit complaints.
grant insert on table public.help_requests to anon, authenticated;
grant usage, select on sequence public.help_requests_id_seq to anon, authenticated;

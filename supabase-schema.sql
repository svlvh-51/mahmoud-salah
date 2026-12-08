-- supabase-schema.sql
-- Record of the database setup that is live behind the reviews section of
-- https://svlvh-51.github.io/mahmoud-salah/
-- Supabase project: mrjlvdctdoncetzfcikt
--
-- This file mirrors what is actually running in that project today: the table,
-- its columns and types, the check constraints, the index, row level security,
-- every policy and the grants. It is a record, not a migration to be re-run on
-- a fresh project (though it can be used to rebuild the same setup).
--
-- No keys or secrets here on purpose. The public anon key that the page uses is
-- readable in index.html; the service role key is never stored in the site or
-- in this repository.
--
-- Written 2026-12-08.

-- Table -------------------------------------------------------------------
create table public.reviews (
  id         uuid primary key default gen_random_uuid(),
  name       text not null check (char_length(btrim(name)) between 2 and 60),
  project    text not null check (char_length(btrim(project)) between 2 and 60),
  body       text not null check (char_length(btrim(body)) between 10 and 600),
  rating     smallint not null check (rating between 1 and 5),
  created_at timestamptz not null default now()
);

-- Index used by the site when it loads the newest reviews ------------------
create index reviews_created_at_idx on public.reviews (created_at desc);

-- Row level security ------------------------------------------------------
alter table public.reviews enable row level security;

-- Policies as they exist now ----------------------------------------------
-- Anyone (visitor, not signed in) may read the reviews.
create policy reviews_read on public.reviews
  for select
  using (true);

-- Anyone may add a review. Nothing may be edited afterwards: there is no
-- update policy, so updates are refused for every role.
create policy reviews_insert on public.reviews
  for insert
  to anon, authenticated
  with check (true);

-- Only Mahmoud's own account may delete a review. Enforced by the database,
-- not by the page: any other caller, signed in or not, gets nothing deleted.
create policy reviews_owner_delete on public.reviews
  for delete
  to authenticated
  using (auth.uid() = 'c50920f7-0b10-494b-b202-c51011c2aa50'::uuid);

-- Grants ------------------------------------------------------------------
grant select, insert on public.reviews to anon, authenticated;
grant delete on public.reviews to authenticated;

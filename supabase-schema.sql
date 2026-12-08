-- Portfolio reviews schema (isolated Supabase project: mahmoud-salah-site / jqhrseiyjypdzsynnqbw)
create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  author_name text not null,
  avatar_url text,
  body text not null check (char_length(body) between 1 and 1200),
  created_at timestamptz not null default now()
);
alter table public.reviews enable row level security;
create policy reviews_read on public.reviews for select to anon, authenticated using (true);
create policy reviews_insert on public.reviews for insert to authenticated with check (auth.uid() = user_id);
create policy reviews_delete on public.reviews for delete to authenticated using ((auth.jwt() ->> 'email') = 'svlvh51@gmail.com');

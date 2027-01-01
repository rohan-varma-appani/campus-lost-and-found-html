-- Run this in Supabase Dashboard -> SQL Editor -> New query -> Run
-- Safe to run on both new and existing QuadFind databases.

create table if not exists public.quadfind_items (
  id text primary key,
  status text not null check (status in ('lost', 'found', 'returned')),
  title text not null check (char_length(title) between 2 and 120),
  category text not null default 'other',
  location text not null,
  spot text not null default '',
  date text not null,
  description text not null check (char_length(description) <= 1000),
  custody text not null default '',
  reward text not null default '',
  contact_name text not null,
  contact_email text not null,
  photo text not null default '' check (char_length(photo) <= 600000),
  claims jsonb not null default '[]'::jsonb,
  pin_hash text not null default '',
  user_created boolean not null default true,
  created_at bigint not null,
  updated_at bigint not null
);

-- Upgrade existing table to support per-report Edit/Delete PINs
alter table public.quadfind_items
  add column if not exists pin_hash text not null default '';

alter table public.quadfind_items enable row level security;

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on table public.quadfind_items to anon, authenticated;

drop policy if exists "Public read quadfind_items" on public.quadfind_items;
create policy "Public read quadfind_items"
  on public.quadfind_items for select
  using (true);

drop policy if exists "Public insert quadfind_items" on public.quadfind_items;
create policy "Public insert quadfind_items"
  on public.quadfind_items for insert
  with check (true);

drop policy if exists "Public update quadfind_items" on public.quadfind_items;
create policy "Public update quadfind_items"
  on public.quadfind_items for update
  using (true)
  with check (true);

drop policy if exists "Public delete quadfind_items" on public.quadfind_items;
create policy "Public delete quadfind_items"
  on public.quadfind_items for delete
  using (true);

-- Enable real-time sync safely (no error if re-run)
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'quadfind_items'
  ) then
    alter publication supabase_realtime add table public.quadfind_items;
  end if;
end $$;

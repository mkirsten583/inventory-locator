-- Inventory Locator: run once in Supabase > SQL Editor (safe to run again).
-- Use the same Supabase project and the same sign-in user as the Exercise Tool ("Browser Tools").
-- Each signed-in user can only see and change their own rows and their own files.

-- Items
create table if not exists public.inventory_items (
  id                 text primary key,
  user_id            uuid not null default auth.uid() references auth.users(id) on delete cascade,
  description        text not null,
  quantity           integer not null default 1 check (quantity >= 1),
  keywords           text[] not null default '{}',
  web_link           text not null default '',
  onenote_link       text not null default '',
  location           text not null default '',
  container          text not null default '',
  drawer             text not null default '',
  location_notes     text not null default '',
  container_image_id text,                       -- id of a row in inventory_containers (not enforced, so a deleted container image never blocks anything)
  show_drawer_point  boolean not null default false,
  marker_x           numeric(5,1),               -- percent across the container image
  marker_y           numeric(5,1),               -- percent down the container image
  file               jsonb,                      -- the photo: {id, name, size, sb}; stored at <user id>/<id> in the bucket
  rev                integer not null default 1,
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);
create index if not exists inventory_items_user_created on public.inventory_items (user_id, created_at desc);

alter table public.inventory_items enable row level security;
drop policy if exists "own inventory items" on public.inventory_items;
create policy "own inventory items" on public.inventory_items
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

revoke all on public.inventory_items from anon;
grant select, insert, update, delete on public.inventory_items to authenticated;

-- Container images (a picture of a shelf, cabinet or drawer unit that items can point to)
create table if not exists public.inventory_containers (
  id          text primary key,
  user_id     uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name        text not null,
  file        jsonb,                             -- the picture: {id, name, size, sb}
  rev         integer not null default 1,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists inventory_containers_user_created on public.inventory_containers (user_id, created_at);

alter table public.inventory_containers enable row level security;
drop policy if exists "own inventory containers" on public.inventory_containers;
create policy "own inventory containers" on public.inventory_containers
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

revoke all on public.inventory_containers from anon;
grant select, insert, update, delete on public.inventory_containers to authenticated;

-- File storage: a private bucket for item photos and container pictures.
insert into storage.buckets (id, name, public, file_size_limit)
values ('inventory-files', 'inventory-files', false, 10485760)
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit;

drop policy if exists "own inventory files: read" on storage.objects;
create policy "own inventory files: read" on storage.objects for select to authenticated
  using (bucket_id = 'inventory-files' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "own inventory files: add" on storage.objects;
create policy "own inventory files: add" on storage.objects for insert to authenticated
  with check (bucket_id = 'inventory-files' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "own inventory files: replace" on storage.objects;
create policy "own inventory files: replace" on storage.objects for update to authenticated
  using (bucket_id = 'inventory-files' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'inventory-files' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "own inventory files: delete" on storage.objects;
create policy "own inventory files: delete" on storage.objects for delete to authenticated
  using (bucket_id = 'inventory-files' and (storage.foldername(name))[1] = (select auth.uid())::text);

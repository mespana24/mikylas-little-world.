-- Run once in Supabase > SQL Editor
create table public.admins (user_id uuid primary key references auth.users on delete cascade);
alter table public.admins enable row level security;

create function public.is_admin() returns boolean
language sql security definer stable set search_path = public
as $$ select exists(select 1 from admins where user_id = auth.uid()) $$;

create table public.items (
  id uuid primary key default gen_random_uuid(),
  type text not null check (type in ('photo','video','memory','favorite')),
  title text default '', body text default '', category text default '',
  date date default current_date,
  path text, thumb text,
  published boolean not null default false,
  created_at timestamptz default now()
);
alter table public.items enable row level security;
create policy "read published" on public.items for select using (published or is_admin());
create policy "admin writes" on public.items for all using (is_admin()) with check (is_admin());

create table public.settings (id int primary key check (id = 1), data jsonb not null default '{}');
alter table public.settings enable row level security;
create policy "public read" on public.settings for select using (true);
create policy "admin writes" on public.settings for all using (is_admin()) with check (is_admin());
insert into public.settings values (1, '{}');

-- Private bucket: 50 MB limit, images and videos only
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('media','media', false, 52428800,
  array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','video/quicktime']);

create policy "view published media" on storage.objects for select using (
  bucket_id = 'media' and (
    public.is_admin()
    or exists (select 1 from public.items i where i.published and (i.path = objects.name or i.thumb = objects.name))
    or exists (select 1 from public.settings s where s.data->>'avatar' = objects.name)
  ));
create policy "admin upload" on storage.objects for insert with check (bucket_id = 'media' and public.is_admin());
create policy "admin delete" on storage.objects for delete using (bucket_id = 'media' and public.is_admin());

-- AFTER creating your user in Authentication > Users, run this with your email:
-- insert into public.admins select id from auth.users where email = 'YOUR_EMAIL';

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default ''
);

create table if not exists public.gift_options (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  title text not null check (char_length(trim(title)) between 1 and 120),
  image_path text not null,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.gift_options enable row level security;

grant usage on schema public to authenticated;
grant select on public.profiles to authenticated;
grant select, insert, update, delete on public.gift_options to authenticated;

drop policy if exists "Signed-in users can view family profiles" on public.profiles;
create policy "Signed-in users can view family profiles"
  on public.profiles for select to authenticated using (true);

drop policy if exists "Signed-in users can view family gift options" on public.gift_options;
create policy "Signed-in users can view family gift options"
  on public.gift_options for select to authenticated using (true);

drop policy if exists "Users can add their own gift options" on public.gift_options;
create policy "Users can add their own gift options"
  on public.gift_options for insert to authenticated with check (user_id = (select auth.uid()));

drop policy if exists "Users can edit their own gift options" on public.gift_options;
create policy "Users can edit their own gift options"
  on public.gift_options for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists "Users can delete their own gift options" on public.gift_options;
create policy "Users can delete their own gift options"
  on public.gift_options for delete to authenticated using (user_id = (select auth.uid()));

create table if not exists public.turtle_comments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 300),
  created_at timestamptz not null default now()
);

create table if not exists public.turtle_support (
  user_id uuid not null references public.profiles (id) on delete cascade,
  target_key text not null default 'turtle',
  created_at timestamptz not null default now(),
  primary key (user_id, target_key)
);

alter table public.turtle_comments enable row level security;
alter table public.turtle_support enable row level security;

grant select, insert, delete on public.turtle_comments to authenticated;
grant select, insert, delete on public.turtle_support to authenticated;

drop policy if exists "Signed-in users can view turtle comments" on public.turtle_comments;
create policy "Signed-in users can view turtle comments"
  on public.turtle_comments for select to authenticated using (true);

drop policy if exists "Users can add turtle comments" on public.turtle_comments;
create policy "Users can add turtle comments"
  on public.turtle_comments for insert to authenticated
  with check (user_id = (select auth.uid()));

drop policy if exists "Users can delete their turtle comments" on public.turtle_comments;
create policy "Users can delete their turtle comments"
  on public.turtle_comments for delete to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists "Signed-in users can view turtle hearts" on public.turtle_support;
create policy "Signed-in users can view turtle hearts"
  on public.turtle_support for select to authenticated using (true);

drop policy if exists "Users can support the turtle" on public.turtle_support;
create policy "Users can support the turtle"
  on public.turtle_support for insert to authenticated
  with check (user_id = (select auth.uid()) and target_key = 'turtle');

drop policy if exists "Users can remove their turtle heart" on public.turtle_support;
create policy "Users can remove their turtle heart"
  on public.turtle_support for delete to authenticated
  using (user_id = (select auth.uid()) and target_key = 'turtle');

create or replace function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'display_name'), ''), nullif(split_part(coalesce(new.email, ''), '@', 1), ''), 'Familiar')
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile
after insert on auth.users
for each row execute function public.create_profile_for_new_user();

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('gift-images', 'gift-images', true, 5242880, array['image/jpeg', 'image/png', 'image/webp', 'image/gif'])
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Signed-in users can upload images to their own folder" on storage.objects;
create policy "Signed-in users can upload images to their own folder"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'gift-images' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "Signed-in users can delete images in their own folder" on storage.objects;
create policy "Signed-in users can delete images in their own folder"
  on storage.objects for delete to authenticated
  using (bucket_id = 'gift-images' and (storage.foldername(name))[1] = (select auth.uid())::text);

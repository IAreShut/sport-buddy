-- Sport Buddy API access and row-level security
-- Run in the Supabase SQL Editor after the starter tables and admin profile exist.

create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = (select auth.uid())
      and p.role = 'admin'
      and p.is_suspended = false
  );
$$;

revoke all on function private.is_admin() from public, anon;
grant execute on function private.is_admin() to authenticated;

-- Create member profiles for future Auth users. Admins stay manually assigned.
create or replace function public.handle_new_user_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(nullif(new.raw_user_meta_data ->> 'full_name', ''), 'Sport Buddy Player'),
    new.email,
    'member'
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

revoke all on function public.handle_new_user_profile() from public, anon, authenticated;
drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile
after insert on auth.users
for each row execute procedure public.handle_new_user_profile();

-- Remove these named policies first so this setup can be rerun safely.
drop policy if exists "Read active sports" on public.sports_categories;
drop policy if exists "Admins manage sports" on public.sports_categories;
drop policy if exists "Read open activities" on public.activities;
drop policy if exists "Admins manage activities" on public.activities;
drop policy if exists "Read own profile" on public.profiles;
drop policy if exists "Admins read profiles" on public.profiles;
drop policy if exists "Admins update profiles" on public.profiles;
drop policy if exists "Read own signups" on public.activity_signups;
drop policy if exists "Admins manage signups" on public.activity_signups;
drop policy if exists "Members join open activities" on public.activity_signups;
drop policy if exists "Members cancel own signup" on public.activity_signups;
drop policy if exists "Read own photo submissions" on public.photo_submissions;
drop policy if exists "Admins manage photo submissions" on public.photo_submissions;
drop policy if exists "Members submit photos" on public.photo_submissions;

-- Active sports are readable by visitors; only admins manage categories.
create policy "Read active sports"
on public.sports_categories for select
to anon, authenticated
using (is_active = true);

create policy "Admins manage sports"
on public.sports_categories for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

-- Visitors can browse open/full activities; only admins manage activities.
create policy "Read open activities"
on public.activities for select
to anon, authenticated
using (status in ('open', 'full'));

create policy "Admins manage activities"
on public.activities for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

-- Members read only their profile; admins can read and update all profiles.
create policy "Read own profile"
on public.profiles for select
to authenticated
using (id = (select auth.uid()));

create policy "Admins read profiles"
on public.profiles for select
to authenticated
using (private.is_admin());

create policy "Admins update profiles"
on public.profiles for update
to authenticated
using (private.is_admin())
with check (private.is_admin());

-- Members view their own signups, join open activities and cancel their signup.
create policy "Read own signups"
on public.activity_signups for select
to authenticated
using (user_id = (select auth.uid()));

create policy "Admins manage signups"
on public.activity_signups for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

create policy "Members join open activities"
on public.activity_signups for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and status = 'joined'
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_suspended = false
  )
  and exists (
    select 1 from public.activities a
    where a.id = activity_id
      and a.status = 'open'
  )
);

create policy "Members cancel own signup"
on public.activity_signups for update
to authenticated
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and status = 'cancelled'
);

-- Members submit pending photos and view their own; admins review all.
create policy "Read own photo submissions"
on public.photo_submissions for select
to authenticated
using (user_id = (select auth.uid()));

create policy "Admins manage photo submissions"
on public.photo_submissions for all
to authenticated
using (private.is_admin())
with check (private.is_admin());

create policy "Members submit photos"
on public.photo_submissions for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and status = 'pending'
  and reviewed_by is null
);

-- Explicitly expose required tables to the Data API; RLS still limits rows.
grant usage on schema public to anon, authenticated;
grant select on public.sports_categories, public.activities to anon, authenticated;
grant select, insert, update, delete on public.sports_categories to authenticated;
grant select, insert, update, delete on public.activities to authenticated;
grant select, update on public.profiles to authenticated;
grant select, insert, update on public.activity_signups to authenticated;
grant select, insert, update on public.photo_submissions to authenticated;
grant usage, select on all sequences in schema public to authenticated;

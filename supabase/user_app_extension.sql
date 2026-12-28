-- =============================================================================
-- Sport Buddy — User Mobile App Additive Schema & RLS Extension
-- =============================================================================
-- Purpose:
--   Extends the existing Supabase database used by Sport-Buddy-Project-transfer
--   (Web Admin) to support all 7 User Mobile App requirements without modifying
--   or dropping any existing Admin policies.
--
-- Prerequisites:
--   - Existing tables from Admin setup:
--       public.profiles (id uuid, full_name text, email text, role text, is_suspended boolean)
--       public.sports_categories (id bigint, name text, slug text, is_active boolean)
--       public.activities (id bigint, title text, sport_id bigint, location text,
--                          starts_at timestamptz, max_players int, status text,
--                          created_by uuid, created_at timestamptz)
--       public.activity_signups (activity_id bigint, user_id uuid, status text)
--       public.photo_submissions (user_id uuid, status text, reviewed_by uuid)
--   - Existing helper function: private.is_admin()
--
-- Safety:
--   - Idempotent: safe to re-run (uses IF NOT EXISTS and DROP POLICY IF EXISTS).
--   - Non-destructive: does NOT alter or delete existing Admin rows or policies.
--   - Review column types (especially activities.id and sports_categories.id)
--     in the Supabase Table Editor before executing against a live project.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. PROFILES: Player Profile Extensions, Self-Update & Safe Teammate View
-- -----------------------------------------------------------------------------
alter table public.profiles
  add column if not exists location text not null default '',
  add column if not exists skill_level text not null default 'Beginner'
    check (skill_level in ('Beginner', 'Intermediate', 'Advanced')),
  add column if not exists availability text not null default 'Weeknights & Weekends',
  add column if not exists favourite_sport_ids bigint[] not null default '{}',
  add column if not exists avatar_url text,
  add column if not exists bio text not null default '',
  add column if not exists is_discoverable boolean not null default true,
  add column if not exists updated_at timestamptz not null default now();

-- Block non-admins from escalating role, unsuspending themselves, or altering email.
-- SQL Editor / postgres and service_role (no anon/authenticated JWT) remain allowed.
create or replace function public.prevent_member_privilege_escalation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (
    auth.uid() is not null
    or current_setting('role', true) in ('anon', 'authenticated')
    or coalesce(nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role', '') in ('anon', 'authenticated')
  ) and not coalesce(private.is_admin(), false) then
    if new.role is distinct from old.role then
      raise exception 'Only admins may change profile role';
    end if;
    if new.is_suspended is distinct from old.is_suspended then
      raise exception 'Only admins may change suspension status';
    end if;
    if new.email is distinct from old.email then
      raise exception 'Email cannot be changed directly on profiles';
    end if;
  end if;

  new.updated_at := now();
  return new;
end;
$$;

revoke all on function public.prevent_member_privilege_escalation() from public, anon, authenticated;

drop trigger if exists trg_prevent_member_privilege_escalation on public.profiles;
create trigger trg_prevent_member_privilege_escalation
before update on public.profiles
for each row execute procedure public.prevent_member_privilege_escalation();

drop policy if exists "Members update own profile" on public.profiles;
create policy "Members update own profile"
on public.profiles for update
to authenticated
using (id = (select auth.uid()) and is_suspended = false)
with check (id = (select auth.uid()) and is_suspended = false);

-- Safe directory RPC that omits email/role/suspension internals.
create or replace function public.get_teammate_directory()
returns table (
  id uuid,
  full_name text,
  location text,
  skill_level text,
  availability text,
  favourite_sport_ids bigint[],
  avatar_url text,
  bio text
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    p.id,
    p.full_name,
    p.location,
    p.skill_level,
    p.availability,
    p.favourite_sport_ids,
    p.avatar_url,
    p.bio
  from public.profiles p
  where p.is_discoverable = true
    and p.is_suspended = false
    and p.role = 'member'
  order by p.full_name asc;
$$;

revoke all on function public.get_teammate_directory() from public, anon;
grant execute on function public.get_teammate_directory() to authenticated;

-- -----------------------------------------------------------------------------
-- 2. ACTIVITIES: Coordinates, Description & Member Hosting Policies
-- -----------------------------------------------------------------------------
alter table public.activities
  add column if not exists description text not null default '',
  add column if not exists latitude double precision,
  add column if not exists longitude double precision;

-- Allow explicit 'pending' and 'rejected' statuses on activities for host approval.
do $$
declare
  v_constraint record;
begin
  for v_constraint in
    select c.conname
    from pg_constraint c
    join pg_class t on t.oid = c.conrelid
    join pg_namespace n on n.oid = t.relnamespace
    where n.nspname = 'public'
      and t.relname = 'activities'
      and c.contype = 'c'
      and pg_get_constraintdef(c.oid) ilike '%status%'
  loop
    execute format('alter table public.activities drop constraint %I', v_constraint.conname);
  end loop;

  alter table public.activities
    add constraint activities_status_check
    check (status in ('draft', 'pending', 'open', 'full', 'cancelled', 'completed', 'rejected'));
end;
$$;

drop policy if exists "Members read own hosted activities" on public.activities;
create policy "Members read own hosted activities"
on public.activities for select
to authenticated
using (created_by = (select auth.uid()));

drop policy if exists "Members create own activities" on public.activities;
create policy "Members create own activities"
on public.activities for insert
to authenticated
with check (
  created_by = (select auth.uid())
  and status = 'pending'
  and max_players is not null
  and max_players >= 2
  and starts_at > now()
  and exists (
    select 1 from public.sports_categories sc
    where sc.id = sport_id
      and sc.is_active = true
  )
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_suspended = false
  )
);

drop policy if exists "Members update own activities" on public.activities;
create policy "Members update own activities"
on public.activities for update
to authenticated
using (
  created_by = (select auth.uid())
  and status in ('pending', 'open', 'full', 'cancelled')
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_suspended = false
  )
)
with check (
  created_by = (select auth.uid())
  and status in ('pending', 'open', 'full', 'cancelled')
);

-- Keep capacity, approval rules, and open/full status consistent for hosts and admins.
create or replace function public.validate_activity_capacity_update()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_joined bigint;
begin
  if not coalesce(private.is_admin(), false) then
    if old.status in ('pending', 'rejected') and new.status in ('open', 'full') then
      raise exception 'Only admins may approve hosted activities';
    end if;
    if old.status in ('pending', 'rejected') and new.status = 'rejected' and old.status <> 'rejected' then
      raise exception 'Only admins may reject hosted activities';
    end if;
  end if;

  select count(*)::bigint
    into v_joined
  from public.activity_signups s
  where s.activity_id = new.id
    and s.status = 'joined';

  if new.max_players is not null and new.max_players < v_joined then
    raise exception 'max_players cannot be less than current joined count (%)', v_joined;
  end if;

  if new.status = 'open' and new.max_players is not null and v_joined >= new.max_players then
    new.status := 'full';
  elsif new.status = 'full' and new.max_players is not null and v_joined < new.max_players then
    new.status := 'open';
  end if;

  return new;
end;
$$;

revoke all on function public.validate_activity_capacity_update() from public, anon, authenticated;

drop trigger if exists trg_validate_activity_capacity_update on public.activities;
create trigger trg_validate_activity_capacity_update
before update on public.activities
for each row execute procedure public.validate_activity_capacity_update();

-- Automatically join the host when an admin approves a pending activity to open.
create or replace function public.auto_join_host_on_approve()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if old.status = 'pending' and new.status = 'open' and new.created_by is not null then
    insert into public.activity_signups (activity_id, user_id, status)
    values (new.id, new.created_by, 'joined')
    on conflict (activity_id, user_id) do update set status = 'joined';
  end if;
  return new;
end;
$$;

revoke all on function public.auto_join_host_on_approve() from public, anon, authenticated;

drop trigger if exists trg_auto_join_host_on_approve on public.activities;
create trigger trg_auto_join_host_on_approve
after update of status on public.activities
for each row execute procedure public.auto_join_host_on_approve();

-- -----------------------------------------------------------------------------
-- 3. ACTIVITY SIGNUPS: Live Participant Counts & Automatic Capacity Sync
-- -----------------------------------------------------------------------------
-- Returns only aggregate counts so other users' signup rows stay private.
create or replace function public.get_activity_signup_counts()
returns table (
  activity_id bigint,
  joined_count bigint
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    s.activity_id,
    count(*)::bigint as joined_count
  from public.activity_signups s
  join public.activities a on a.id = s.activity_id
  where s.status = 'joined'
    and (
      a.status in ('open', 'full')
      or (
        (select auth.uid()) is not null
        and (
          a.created_by = (select auth.uid())
          or coalesce(private.is_admin(), false)
        )
      )
    )
  group by s.activity_id;
$$;

revoke all on function public.get_activity_signup_counts() from public;
grant execute on function public.get_activity_signup_counts() to anon, authenticated;

-- Allow non-suspended members to re-join an open activity after previously cancelling.
drop policy if exists "Members rejoin open activities" on public.activity_signups;
create policy "Members rejoin open activities"
on public.activity_signups for update
to authenticated
using (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_suspended = false
  )
)
with check (
  user_id = (select auth.uid())
  and status = 'joined'
  and exists (
    select 1 from public.activities a
    where a.id = activity_id
      and a.status = 'open'
  )
);

-- Guard signup identity immutability and prevent concurrent joins from overbooking.
create or replace function public.enforce_activity_capacity()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_max_players int;
  v_status text;
  v_starts_at timestamptz;
  v_joined bigint;
begin
  if tg_op = 'UPDATE' and not coalesce(private.is_admin(), false) then
    if new.activity_id is distinct from old.activity_id
       or new.user_id is distinct from old.user_id then
      raise exception 'Signup activity and user cannot be changed';
    end if;

    -- Allow idempotent updates when the member is already joined.
    if old.status = 'joined' and new.status = 'joined' then
      return new;
    end if;
  end if;

  if new.status <> 'joined' then
    return new;
  end if;

  select a.max_players, a.status, a.starts_at
    into v_max_players, v_status, v_starts_at
  from public.activities a
  where a.id = new.activity_id
  for update;

  if v_starts_at is not null and v_starts_at <= now() and not coalesce(private.is_admin(), false) then
    raise exception 'Activity has already started or ended';
  end if;

  if v_status is distinct from 'open' and not coalesce(private.is_admin(), false) then
    raise exception 'Activity is not open for joining';
  end if;

  if v_max_players is not null then
    select count(*)::bigint
      into v_joined
    from public.activity_signups s
    where s.activity_id = new.activity_id
      and s.status = 'joined'
      and s.user_id <> new.user_id;

    if v_joined >= v_max_players then
      raise exception 'Activity is already full';
    end if;
  end if;

  return new;
end;
$$;

revoke all on function public.enforce_activity_capacity() from public, anon, authenticated;

drop trigger if exists trg_enforce_activity_capacity on public.activity_signups;
create trigger trg_enforce_activity_capacity
before insert or update on public.activity_signups
for each row execute procedure public.enforce_activity_capacity();

-- Automatically flip activity status between 'open' and 'full' on signup changes.
create or replace function public.sync_activity_capacity_status()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_activity_id bigint;
  v_max_players int;
  v_status text;
  v_starts_at timestamptz;
  v_joined bigint;
begin
  v_activity_id := coalesce(new.activity_id, old.activity_id);

  select a.max_players, a.status, a.starts_at
    into v_max_players, v_status, v_starts_at
  from public.activities a
  where a.id = v_activity_id
  for update;

  if v_status in ('open', 'full')
     and v_max_players is not null
     and (v_starts_at is null or v_starts_at > now()) then
    select count(*)::bigint
      into v_joined
    from public.activity_signups s
    where s.activity_id = v_activity_id
      and s.status = 'joined';

    if v_joined >= v_max_players and v_status <> 'full' then
      update public.activities set status = 'full' where id = v_activity_id;
    elsif v_joined < v_max_players and v_status <> 'open' then
      update public.activities set status = 'open' where id = v_activity_id;
    end if;
  end if;

  return coalesce(new, old);
end;
$$;

revoke all on function public.sync_activity_capacity_status() from public, anon, authenticated;

drop trigger if exists trg_sync_activity_capacity_status on public.activity_signups;
create trigger trg_sync_activity_capacity_status
after insert or update or delete on public.activity_signups
for each row execute procedure public.sync_activity_capacity_status();

-- -----------------------------------------------------------------------------
-- 4. PHOTO SUBMISSIONS & STORAGE BUCKET (activity-photos)
-- -----------------------------------------------------------------------------
alter table public.photo_submissions
  add column if not exists activity_id bigint references public.activities(id) on delete set null,
  add column if not exists caption text not null default '',
  add column if not exists image_path text,
  add column if not exists image_url text,
  add column if not exists created_at timestamptz not null default now();

drop policy if exists "Read approved photo submissions" on public.photo_submissions;
create policy "Read approved photo submissions"
on public.photo_submissions for select
to anon, authenticated
using (status = 'approved');

-- Safe public feed RPC including uploader display name and storage image_path (no email exposed).
-- Drop first because changing RETURNS TABLE columns is not allowed by CREATE OR REPLACE.
drop function if exists public.get_photo_feed();
create or replace function public.get_photo_feed()
returns table (
  id bigint,
  user_id uuid,
  uploader_name text,
  activity_id bigint,
  activity_title text,
  sport_id bigint,
  caption text,
  image_path text,
  image_url text,
  status text,
  created_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    ps.id,
    ps.user_id,
    coalesce(p.full_name, 'Sport Buddy Player') as uploader_name,
    ps.activity_id,
    a.title as activity_title,
    a.sport_id,
    ps.caption,
    ps.image_path,
    ps.image_url,
    ps.status,
    ps.created_at
  from public.photo_submissions ps
  left join public.profiles p on p.id = ps.user_id
  left join public.activities a on a.id = ps.activity_id
  where ps.status = 'approved'
     or coalesce(private.is_admin(), false)
  order by ps.created_at desc;
$$;

revoke all on function public.get_photo_feed() from public;
grant execute on function public.get_photo_feed() to anon, authenticated;

-- Create private Storage bucket for activity photos rendered via short-lived signed URLs.
insert into storage.buckets (id, name, public)
values ('activity-photos', 'activity-photos', false)
on conflict (id) do update set public = false;

-- Photos publish directly as approved; admin moderation applies to hosted activities instead.
drop policy if exists "Members submit photos" on public.photo_submissions;
create policy "Members submit photos"
on public.photo_submissions for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and status = 'approved'
  and reviewed_by is null
  and image_url is null
  and (image_path is null or image_path like (select auth.uid())::text || '/%')
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_suspended = false
  )
);

-- Split anon and authenticated SELECT policies so anon never calls revoked private.is_admin().
drop policy if exists "Public view activity photos" on storage.objects;
drop policy if exists "View permitted activity photos" on storage.objects;
drop policy if exists "Anon view approved activity photos" on storage.objects;
drop policy if exists "Authenticated view permitted activity photos" on storage.objects;

create policy "Anon view approved activity photos"
on storage.objects for select
to anon
using (
  bucket_id = 'activity-photos'
  and exists (
    select 1 from public.photo_submissions ps
    where ps.image_path = name
      and ps.status = 'approved'
  )
);

create policy "Authenticated view permitted activity photos"
on storage.objects for select
to authenticated
using (
  bucket_id = 'activity-photos'
  and (
    (storage.foldername(name))[1] = (select auth.uid())::text
    or coalesce(private.is_admin(), false)
    or exists (
      select 1 from public.photo_submissions ps
      where ps.image_path = name
        and ps.status = 'approved'
    )
  )
);

drop policy if exists "Members upload own activity photos" on storage.objects;
create policy "Members upload own activity photos"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'activity-photos'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_suspended = false
  )
);

drop policy if exists "Members delete own activity photos" on storage.objects;
create policy "Members delete own activity photos"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'activity-photos'
  and (
    (storage.foldername(name))[1] = (select auth.uid())::text
    or private.is_admin()
  )
);

-- -----------------------------------------------------------------------------
-- 5. ACTIVITY COMMENTS (Inline interaction on Activity Detail Sheet)
-- -----------------------------------------------------------------------------
create table if not exists public.activity_comments (
  id bigint generated always as identity primary key,
  activity_id bigint not null references public.activities(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 500),
  created_at timestamptz not null default now()
);

create index if not exists idx_activity_comments_activity_id
  on public.activity_comments (activity_id, created_at asc);

alter table public.activity_comments enable row level security;

drop policy if exists "Read comments on visible activities" on public.activity_comments;
create policy "Read comments on visible activities"
on public.activity_comments for select
to authenticated
using (
  (
    coalesce(private.is_admin(), false)
    or exists (
      select 1 from public.profiles p
      where p.id = (select auth.uid())
        and p.is_suspended = false
    )
  )
  and exists (
    select 1 from public.activities a
    where a.id = activity_id
      and (a.status in ('open', 'full') or a.created_by = (select auth.uid()) or coalesce(private.is_admin(), false))
  )
);

drop policy if exists "Members post comments" on public.activity_comments;
create policy "Members post comments"
on public.activity_comments for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_suspended = false
  )
  and exists (
    select 1 from public.activities a
    where a.id = activity_id
      and a.status in ('open', 'full')
  )
);

drop policy if exists "Members delete own comments" on public.activity_comments;
create policy "Members delete own comments"
on public.activity_comments for delete
to authenticated
using (user_id = (select auth.uid()) or private.is_admin());

-- Safe comment feed RPC including commenter name (no email exposed).
create or replace function public.get_activity_comments(p_activity_id bigint)
returns table (
  id bigint,
  activity_id bigint,
  user_id uuid,
  author_name text,
  body text,
  created_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    c.id,
    c.activity_id,
    c.user_id,
    coalesce(p.full_name, 'Sport Buddy Player') as author_name,
    c.body,
    c.created_at
  from public.activity_comments c
  left join public.profiles p on p.id = c.user_id
  where c.activity_id = p_activity_id
    and (
      coalesce(private.is_admin(), false)
      or exists (
        select 1 from public.profiles p
        where p.id = (select auth.uid())
          and p.is_suspended = false
      )
    )
    and exists (
      select 1 from public.activities a
      where a.id = p_activity_id
        and (a.status in ('open', 'full') or a.created_by = (select auth.uid()) or coalesce(private.is_admin(), false))
    )
  order by c.created_at asc;
$$;

revoke all on function public.get_activity_comments(bigint) from public, anon;
grant execute on function public.get_activity_comments(bigint) to authenticated;

-- -----------------------------------------------------------------------------
-- 6. COMMUNITY & DIRECT MESSAGES (Chats Tab)
-- -----------------------------------------------------------------------------
-- thread_key conventions:
--   - 'community:general' or 'sport:<slug>' (public to authenticated members)
--   - 'dm:<lower_uuid>_<higher_uuid>'        (visible only to those two users)
create table if not exists public.community_messages (
  id bigint generated always as identity primary key,
  thread_key text not null check (char_length(trim(thread_key)) between 3 and 120),
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 1000),
  created_at timestamptz not null default now()
);

create index if not exists idx_community_messages_thread
  on public.community_messages (thread_key, created_at asc);

alter table public.community_messages enable row level security;

drop policy if exists "Read permitted messages" on public.community_messages;
create policy "Read permitted messages"
on public.community_messages for select
to authenticated
using (
  coalesce(private.is_admin(), false)
  or (
    exists (
      select 1 from public.profiles p
      where p.id = (select auth.uid())
        and p.is_suspended = false
    )
    and (
      thread_key = 'community:general'
      or exists (
        select 1 from public.sports_categories sc
        where sc.is_active = true
          and thread_key = 'sport:' || sc.slug
      )
      or (
        thread_key ~ '^dm:[0-9a-f-]{36}_[0-9a-f-]{36}$'
        and (
          split_part(substring(thread_key from 4), '_', 1) = (select auth.uid())::text
          or split_part(substring(thread_key from 4), '_', 2) = (select auth.uid())::text
        )
      )
    )
  )
);

drop policy if exists "Send permitted messages" on public.community_messages;
create policy "Send permitted messages"
on public.community_messages for insert
to authenticated
with check (
  sender_id = (select auth.uid())
  and thread_key = trim(thread_key)
  and exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid())
      and p.is_suspended = false
  )
  and (
    thread_key = 'community:general'
    or exists (
      select 1 from public.sports_categories sc
      where sc.is_active = true
        and thread_key = 'sport:' || sc.slug
    )
    or (
      thread_key ~ '^dm:[0-9a-f-]{36}_[0-9a-f-]{36}$'
      and split_part(substring(thread_key from 4), '_', 1) < split_part(substring(thread_key from 4), '_', 2)
      and (
        split_part(substring(thread_key from 4), '_', 1) = (select auth.uid())::text
        or split_part(substring(thread_key from 4), '_', 2) = (select auth.uid())::text
      )
      and exists (
        select 1 from public.profiles recipient
        where recipient.is_suspended = false
          and recipient.id::text = case
            when split_part(substring(thread_key from 4), '_', 1) = (select auth.uid())::text
              then split_part(substring(thread_key from 4), '_', 2)
            else split_part(substring(thread_key from 4), '_', 1)
          end
          and (
            recipient.is_discoverable = true
            or exists (
              select 1 from public.community_messages existing
              where existing.thread_key = community_messages.thread_key
            )
          )
      )
    )
  )
);

drop policy if exists "Delete own messages" on public.community_messages;
create policy "Delete own messages"
on public.community_messages for delete
to authenticated
using (sender_id = (select auth.uid()) or private.is_admin());

-- Safe message RPC including sender display name (no email exposed).
create or replace function public.get_community_messages(p_thread_key text)
returns table (
  id bigint,
  thread_key text,
  sender_id uuid,
  sender_name text,
  body text,
  created_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    m.id,
    m.thread_key,
    m.sender_id,
    coalesce(p.full_name, 'Sport Buddy Player') as sender_name,
    m.body,
    m.created_at
  from public.community_messages m
  left join public.profiles p on p.id = m.sender_id
  where m.thread_key = p_thread_key
    and (
      coalesce(private.is_admin(), false)
      or (
        exists (
          select 1 from public.profiles viewer
          where viewer.id = (select auth.uid())
            and viewer.is_suspended = false
        )
        and (
          p_thread_key = 'community:general'
          or exists (
            select 1 from public.sports_categories sc
            where sc.is_active = true
              and p_thread_key = 'sport:' || sc.slug
          )
          or (
            p_thread_key ~ '^dm:[0-9a-f-]{36}_[0-9a-f-]{36}$'
            and (
              split_part(substring(p_thread_key from 4), '_', 1) = (select auth.uid())::text
              or split_part(substring(p_thread_key from 4), '_', 2) = (select auth.uid())::text
            )
          )
        )
      )
    )
  order by m.created_at asc;
$$;

revoke all on function public.get_community_messages(text) from public, anon;
grant execute on function public.get_community_messages(text) to authenticated;

-- -----------------------------------------------------------------------------
-- 7. GRANTS & REALTIME
-- -----------------------------------------------------------------------------
grant select, insert, delete on public.activity_comments to authenticated;
grant select, insert, delete on public.community_messages to authenticated;
grant delete on public.photo_submissions to authenticated;
grant usage, select on all sequences in schema public to authenticated;

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'activity_comments'
  ) then
    alter publication supabase_realtime add table public.activity_comments;
  end if;

  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'community_messages'
  ) then
    alter publication supabase_realtime add table public.community_messages;
  end if;
exception
  when undefined_object then
    -- supabase_realtime publication not present in this environment; skip safely.
    null;
end;
$$;

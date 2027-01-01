-- =============================================================================
-- Sport Buddy — Dynamic Venues Table & 60 Klang Valley Venues Seed
-- =============================================================================
-- Run in the Supabase SQL Editor for the Sport Buddy project.
-- Idempotent: safe to re-run (uses IF NOT EXISTS, DROP POLICY IF EXISTS,
-- and ON CONFLICT DO NOTHING so Admin edits are preserved).
--
-- Prerequisites:
--   - public.sports_categories (id bigint, name text, slug text, is_active boolean)
--   - private.is_admin()
-- =============================================================================

create table if not exists public.venues (
  id bigint generated always as identity primary key,
  name text not null,
  area text not null default '',
  region text not null default 'Klang Valley',
  sport_id bigint not null references public.sports_categories(id) on delete restrict,
  latitude double precision check (latitude is null or (latitude >= -90 and latitude <= 90)),
  longitude double precision check (longitude is null or (longitude >= -180 and longitude <= 180)),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  constraint venues_lat_lng_pair check ((latitude is null) = (longitude is null)),
  constraint venues_unique_name_sport unique (name, sport_id)
);

alter table public.venues enable row level security;

drop policy if exists "Read active venues" on public.venues;
drop policy if exists "Admins manage venues" on public.venues;

create policy "Read active venues"
on public.venues for select
to anon, authenticated
using (is_active = true);

create policy "Admins manage venues"
on public.venues for all
to authenticated
using (coalesce(private.is_admin(), false))
with check (coalesce(private.is_admin(), false));

grant select on public.venues to anon, authenticated;
grant insert, update, delete on public.venues to authenticated;
grant usage, select on sequence public.venues_id_seq to authenticated;

-- -----------------------------------------------------------------------------
-- Seed: 60 Klang Valley venues (10 per sport)
-- Note: Venues with NULL latitude/longitude did not have a single verified
-- pinpoint coordinate in web lookup; filter "Missing coords" in Admin -> Venues
-- to confirm and add exact Google Maps coordinates.
-- -----------------------------------------------------------------------------
with seed(sport_slug, name, area, region, latitude, longitude) as (
  values
    -- 1. Padel (10)
    ('padel', 'ASCARO Padel & Social Club', 'Bandar Utama, Petaling Jaya', 'Klang Valley', 3.1502, 101.6153),
    ('padel', 'City Padel KL', 'KLCC, Kuala Lumpur', 'Klang Valley', 3.1578, 101.7135),
    ('padel', 'Joy Division Padel', 'Petaling Jaya', 'Klang Valley', 3.0886, 101.6331),
    ('padel', 'PadelDepot', 'Sentul, Kuala Lumpur', 'Klang Valley', 3.1812, 101.6835),
    ('padel', 'Padelground', 'Bukit Kiara, Kuala Lumpur', 'Klang Valley', 3.1432, 101.6421),
    ('padel', 'Pop Padel', 'Bamboo Hills, Kuala Lumpur', 'Klang Valley', 3.1975, 101.6854),
    ('padel', 'Jom Padel', 'Jalan Ampang, Kuala Lumpur', 'Klang Valley', 3.1598, 101.7383),
    ('padel', 'The Rally Padel Club', 'Quill City Mall, Kuala Lumpur', 'Klang Valley', 3.1572, 101.7001),
    ('padel', 'Skycourts Padel & Pickle', 'KLCC, Kuala Lumpur', 'Klang Valley', 3.1581, 101.7162),
    ('padel', 'Reserve Pickle & Padel', 'Kota Damansara, Selangor', 'Klang Valley', 3.1551, 101.5897),

    -- 2. Pickleball (10)
    ('pickleball', 'Pickle Social Club', 'Bukit Kiara, Kuala Lumpur', 'Klang Valley', 3.14085, 101.64397),
    ('pickleball', 'PickleDepot', 'Sentul, Kuala Lumpur', 'Klang Valley', 3.18302, 101.68780),
    ('pickleball', 'Stadium Pickleball KWC', 'Pudu, Kuala Lumpur', 'Klang Valley', 3.13610, 101.70843),
    ('pickleball', 'Hyprground', 'Seksyen 19, Petaling Jaya', 'Klang Valley', null::double precision, null::double precision),
    ('pickleball', 'Grand Rally Pickleball', 'Seksyen 7, Shah Alam', 'Klang Valley', 3.06570, 101.48887),
    ('pickleball', 'Pickle Point', 'Sungai Penchala, Kuala Lumpur', 'Klang Valley', null::double precision, null::double precision),
    ('pickleball', 'Pickle In The Sky', 'Bukit Ceylon, Kuala Lumpur', 'Klang Valley', 3.15048, 101.70724),
    ('pickleball', 'KL City Pickleball', 'Kampung Pandan, Kuala Lumpur', 'Klang Valley', 3.13860, 101.72462),
    ('pickleball', '9Pickle', 'Setia Alam, Selangor', 'Klang Valley', null::double precision, null::double precision),
    ('pickleball', 'DINKiT Pickleball', 'Kota Kemuning, Shah Alam', 'Klang Valley', null::double precision, null::double precision),

    -- 3. Futsal (10)
    ('futsal', 'Republic of Futsal', 'Seksyen 51A, Petaling Jaya', 'Klang Valley', null::double precision, null::double precision),
    ('futsal', 'Futsalhub @ Sunsuria Avenue', 'Kota Damansara, Selangor', 'Klang Valley', 3.1551, 101.5897),
    ('futsal', 'The Sports Barn PJ', 'Petaling Jaya', 'Klang Valley', null::double precision, null::double precision),
    ('futsal', 'Centre Mart Futsal Centre', 'Setapak, Kuala Lumpur', 'Klang Valley', null::double precision, null::double precision),
    ('futsal', 'Galacticos de Futsal', 'Ampang, Selangor', 'Klang Valley', 3.10768, 101.75155),
    ('futsal', 'BBC Best Bola Challenger Futsal Center', 'Setapak, Kuala Lumpur', 'Klang Valley', null::double precision, null::double precision),
    ('futsal', 'Sports Seven Futsal Centre', 'Wangsa Maju, Kuala Lumpur', 'Klang Valley', 3.20465, 101.72747),
    ('futsal', 'Padang @ 1 Utama', 'Bandar Utama, Petaling Jaya', 'Klang Valley', 3.1502, 101.6153),
    ('futsal', 'LGM Futsal Court', 'Jalan Ampang, Kuala Lumpur', 'Klang Valley', null::double precision, null::double precision),
    ('futsal', 'Dwi Emas Sports Complex', 'Seksyen 14, Shah Alam', 'Klang Valley', 3.07294, 101.52479),

    -- 4. Tennis (10)
    ('tennis', 'Tun Razak National Tennis Centre', 'Jalan Duta, Kuala Lumpur', 'Klang Valley', 3.17427, 101.67654),
    ('tennis', 'Kompleks Sukan Titiwangsa', 'Titiwangsa, Kuala Lumpur', 'Klang Valley', 3.17566, 101.70578),
    ('tennis', 'Kompleks Sukan Bangsar', 'Bangsar, Kuala Lumpur', 'Klang Valley', 3.13368, 101.66792),
    ('tennis', 'Duta International Tennis Academy', 'Jalan Duta, Kuala Lumpur', 'Klang Valley', 3.17391, 101.67620),
    ('tennis', 'Kuala Lumpur Indoor Courts (KLIC)', 'Chow Kit, Kuala Lumpur', 'Klang Valley', null::double precision, null::double precision),
    ('tennis', 'Pusat Komuniti Bukit Bandaraya', 'Bangsar, Kuala Lumpur', 'Klang Valley', 3.13841, 101.65903),
    ('tennis', 'Pusat Komuniti Taman Tun Dr Ismail', 'TTDI, Kuala Lumpur', 'Klang Valley', 3.14820, 101.62226),
    ('tennis', 'Rekt-It Club', 'Jalan Ipoh, Kuala Lumpur', 'Klang Valley', null::double precision, null::double precision),
    ('tennis', 'Ace Tennis Academy', 'Petaling Jaya, Selangor', 'Klang Valley', null::double precision, null::double precision),
    ('tennis', 'Time To Tennis @ Citta Mall', 'Ara Damansara, Selangor', 'Klang Valley', null::double precision, null::double precision),

    -- 5. Badminton (10)
    ('badminton', 'W (Sentul) Badminton Centre', 'Sentul, Kuala Lumpur', 'Klang Valley', 3.20217, 101.68861),
    ('badminton', 'Setapak Badminton Centre', 'Setapak, Kuala Lumpur', 'Klang Valley', 3.19750, 101.72369),
    ('badminton', 'OUG Shuttle Bug Sports Centre', 'Taman OUG, Kuala Lumpur', 'Klang Valley', 3.07220, 101.67440),
    ('badminton', 'Pioneer Badminton Academy', 'Shamelin, Kuala Lumpur', 'Klang Valley', 3.12214, 101.74002),
    ('badminton', 'Pro One Badminton Centre', 'Wangsa Maju, Kuala Lumpur', 'Klang Valley', 3.20052, 101.72547),
    ('badminton', 'Lavana 3 Badminton Centre', 'Kepong, Kuala Lumpur', 'Klang Valley', 3.20872, 101.63982),
    ('badminton', 'Sports Arena Sentosa', 'Taman Sri Sentosa, Kuala Lumpur', 'Klang Valley', 3.08091, 101.66329),
    ('badminton', 'Medalist International Sports Centre', 'Puchong, Selangor', 'Klang Valley', 3.02478, 101.60192),
    ('badminton', 'Cheras Badminton Centre', 'Seri Kembangan, Selangor', 'Klang Valley', null::double precision, null::double precision),
    ('badminton', 'FBSA by Nuova Sport Arena', 'Shah Alam, Selangor', 'Klang Valley', null::double precision, null::double precision),

    -- 6. Running (10)
    ('running', 'KLCC Park', 'KLCC, Kuala Lumpur', 'Klang Valley', 3.1556, 101.7148),
    ('running', 'Taman Tasik Titiwangsa', 'Titiwangsa, Kuala Lumpur', 'Klang Valley', 3.1781, 101.7078),
    ('running', 'Perdana Botanical Gardens', 'Tasik Perdana, Kuala Lumpur', 'Klang Valley', 3.1438, 101.6844),
    ('running', 'Desa ParkCity Central Park', 'Desa ParkCity, Kuala Lumpur', 'Klang Valley', 3.1864, 101.6318),
    ('running', 'Bukit Jalil Recreational Park', 'Bukit Jalil, Kuala Lumpur', 'Klang Valley', 3.0529, 101.6758),
    ('running', 'Bukit Kiara Park', 'TTDI, Kuala Lumpur', 'Klang Valley', 3.1479, 101.6327),
    ('running', 'Kepong Metropolitan Park', 'Kepong, Kuala Lumpur', 'Klang Valley', 3.2239, 101.6448),
    ('running', 'Taman Tasik Permaisuri', 'Cheras, Kuala Lumpur', 'Klang Valley', 3.0960, 101.7197),
    ('running', 'Taman Jaya', 'Petaling Jaya, Selangor', 'Klang Valley', 3.1035, 101.6450),
    ('running', 'Taman Tasik Shah Alam', 'Shah Alam, Selangor', 'Klang Valley', 3.0758, 101.5161)
)
insert into public.venues (name, area, region, sport_id, latitude, longitude, is_active)
select
  seed.name,
  seed.area,
  seed.region,
  sc.id,
  seed.latitude,
  seed.longitude,
  true
from seed
join public.sports_categories sc
  on lower(sc.slug) = seed.sport_slug
  or lower(sc.name) = seed.sport_slug
on conflict (name, sport_id) do nothing;

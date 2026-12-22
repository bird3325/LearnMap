-- LearnMap Supabase Schema Migration (generated from khwzgqnwlknawggugznd)
-- Run once in new Supabase SQL Editor: https://supabase.com/dashboard/project/cenavkxogupxpsrjwvlv/sql/new
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS public.api_configs (
  id bigint PRIMARY KEY DEFAULT 1,
  kakao_app_key text,
  neis_api_key text,
  naver_client_id text,
  naver_client_secret text,
  data_go_kr_key text,
  safemap_key text
);

ALTER TABLE public.api_configs ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access api_configs" ON public.api_configs;
CREATE POLICY "Allow public access api_configs" ON public.api_configs FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.api_configs TO anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.blog_posts (
  id text PRIMARY KEY,
  slug text,
  title text NOT NULL,
  category TEXT NOT NULL DEFAULT '학군 분석'::character varying,
  summary text,
  content text NOT NULL,
  thumbnail text,
  tags jsonb DEFAULT '[]'::jsonb,
  author TEXT DEFAULT '학업여지도 리서치팀'::character varying,
  author_role TEXT DEFAULT '수석연구원'::character varying,
  read_time TEXT DEFAULT '4분'::character varying,
  views integer DEFAULT 0,
  likes integer DEFAULT 0,
  is_published boolean DEFAULT true,
  related_schools jsonb DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  images jsonb DEFAULT '[]'::jsonb
);

ALTER TABLE public.blog_posts ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access blog_posts" ON public.blog_posts;
CREATE POLICY "Allow public access blog_posts" ON public.blog_posts FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.blog_posts TO anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.child_profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
  name text NOT NULL DEFAULT '자녀'::text,
  grade text NOT NULL DEFAULT 'm2'::text,
  korean integer NOT NULL DEFAULT 0,
  english integer NOT NULL DEFAULT 0,
  math integer NOT NULL DEFAULT 0
);

ALTER TABLE public.child_profiles ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access child_profiles" ON public.child_profiles;
CREATE POLICY "Allow public access child_profiles" ON public.child_profiles FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.child_profiles TO anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.info_edit_requests (
  id bigint PRIMARY KEY,
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
  target_name text NOT NULL,
  details text NOT NULL,
  contact text
);

ALTER TABLE public.info_edit_requests ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access info_edit_requests" ON public.info_edit_requests;
CREATE POLICY "Allow public access info_edit_requests" ON public.info_edit_requests FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.info_edit_requests TO anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid,
  email TEXT,
  type TEXT NOT NULL,
  title TEXT NOT NULL,
  message text NOT NULL,
  reason text,
  link TEXT,
  is_read boolean DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  send_notification boolean DEFAULT true
);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access notifications" ON public.notifications;
CREATE POLICY "Allow public access notifications" ON public.notifications FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.notifications TO anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.partner_businesses (
  id text PRIMARY KEY,
  user_id text,
  business_type text NOT NULL,
  name text NOT NULL,
  representative text NOT NULL,
  biz_number text,
  phone text NOT NULL,
  email text NOT NULL,
  address text NOT NULL,
  address_detail text,
  status text NOT NULL DEFAULT 'submitted'::text,
  rejection_reason text,
  lat double precision,
  lng double precision,
  profile_data jsonb DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.partner_businesses ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access partner_businesses" ON public.partner_businesses;
CREATE POLICY "Allow public access partner_businesses" ON public.partner_businesses FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.partner_businesses TO anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.partner_subscriptions (
  id text PRIMARY KEY,
  business_id text NOT NULL,
  product_id text NOT NULL,
  product_name text NOT NULL,
  amount integer NOT NULL DEFAULT 0,
  status text NOT NULL DEFAULT 'active'::text,
  start_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  end_date TIMESTAMPTZ,
  payment_method text DEFAULT '카드 자동결제'::text,
  last_payment_date TIMESTAMPTZ DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.partner_subscriptions ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access partner_subscriptions" ON public.partner_subscriptions;
CREATE POLICY "Allow public access partner_subscriptions" ON public.partner_subscriptions FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.partner_subscriptions TO anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.user_neis_profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  student_name TEXT NOT NULL,
  school_name TEXT NOT NULL,
  grade integer NOT NULL,
  class_num integer DEFAULT 1,
  student_num integer DEFAULT 1,
  target_major TEXT,
  allergies jsonb DEFAULT '[]'::jsonb,
  is_connected boolean DEFAULT true,
  synced_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE public.user_neis_profiles ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access user_neis_profiles" ON public.user_neis_profiles;
CREATE POLICY "Allow public access user_neis_profiles" ON public.user_neis_profiles FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.user_neis_profiles TO anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.user_student_grades (
  id BIGSERIAL PRIMARY KEY,
  profile_id uuid NOT NULL,
  semester TEXT NOT NULL DEFAULT '2026-1'::character varying,
  subject_name TEXT NOT NULL,
  raw_score numeric NOT NULL,
  written_score numeric,
  perf_score numeric,
  school_avg numeric NOT NULL,
  std_dev numeric NOT NULL,
  achievement CHAR(1),
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE public.user_student_grades ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access user_student_grades" ON public.user_student_grades;
CREATE POLICY "Allow public access user_student_grades" ON public.user_student_grades FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.user_student_grades TO anon, authenticated, service_role;

CREATE TABLE IF NOT EXISTS public.users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  name TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'parent'::character varying,
  phone TEXT,
  is_active boolean NOT NULL DEFAULT true,
  last_login_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  nickname TEXT,
  postcode TEXT,
  address text,
  address_detail text
);

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Allow public access users" ON public.users;
CREATE POLICY "Allow public access users" ON public.users FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.users TO anon, authenticated, service_role;

GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;

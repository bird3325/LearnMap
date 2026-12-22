-- Safehome 학부모 맞춤 서비스 고도화 - Supabase DDL 가이드
-- 아래 SQL 쿼리를 Supabase SQL Editor에 실행하여 필수 테이블을 생성해 주세요.

-- 1. 자녀 프로필 테이블 (child_profiles)
CREATE TABLE IF NOT EXISTS public.child_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    grade TEXT NOT NULL DEFAULT 'm2',
    korean INTEGER NOT NULL DEFAULT 0,
    english INTEGER NOT NULL DEFAULT 0,
    math INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Row Level Security (RLS) 설정 (개발 편의를 위해 전체 허용 설정)
ALTER TABLE public.child_profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access" ON public.child_profiles FOR SELECT USING (true);
CREATE POLICY "Allow public insert access" ON public.child_profiles FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update access" ON public.child_profiles FOR UPDATE USING (true);
CREATE POLICY "Allow public delete access" ON public.child_profiles FOR DELETE USING (true);


-- 2. 관심 학교 메모 및 순위 테이블 (favorite_school_notes)
CREATE TABLE IF NOT EXISTS public.favorite_school_notes (
    school_id TEXT PRIMARY KEY,
    priority INTEGER NOT NULL DEFAULT 3, -- 1: 1순위, 2: 2순위, 3: 관심 등록
    memo TEXT,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.favorite_school_notes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access" ON public.favorite_school_notes FOR SELECT USING (true);
CREATE POLICY "Allow public upsert access" ON public.favorite_school_notes FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update access" ON public.favorite_school_notes FOR UPDATE USING (true);
CREATE POLICY "Allow public delete access" ON public.favorite_school_notes FOR DELETE USING (true);


-- 3. 잘못된 정보 수정 요청 테이블 (info_edit_requests)
CREATE TABLE IF NOT EXISTS public.info_edit_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    target_name TEXT NOT NULL,
    details TEXT NOT NULL,
    contact TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.info_edit_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access" ON public.info_edit_requests FOR SELECT USING (true);
CREATE POLICY "Allow public insert access" ON public.info_edit_requests FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public delete access" ON public.info_edit_requests FOR DELETE USING (true);


-- 4. 광고 및 제휴 문의 테이블 (ad_inquiries)
CREATE TABLE IF NOT EXISTS public.ad_inquiries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_name TEXT NOT NULL,
    contact TEXT NOT NULL,
    details TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.ad_inquiries ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access" ON public.ad_inquiries FOR SELECT USING (true);
CREATE POLICY "Allow public insert access" ON public.ad_inquiries FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public delete access" ON public.ad_inquiries FOR DELETE USING (true);


-- 5. 학원 정보 신규 등록 요청 테이블 (academy_registration_requests)
CREATE TABLE IF NOT EXISTS public.academy_registration_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    academy_name TEXT NOT NULL,
    address TEXT NOT NULL,
    academy_type TEXT NOT NULL,
    contact TEXT,
    comments TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.academy_registration_requests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access" ON public.academy_registration_requests FOR SELECT USING (true);
CREATE POLICY "Allow public insert access" ON public.academy_registration_requests FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public delete access" ON public.academy_registration_requests FOR DELETE USING (true);


-- 6. 회원 기본 정보 테이블 (users) 및 RLS 보안 해제
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'parent' CHECK (role IN ('parent', 'student', 'admin')),
    phone VARCHAR(20),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    last_login_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 기존 users 테이블에 신규 프로필 컬럼 추가 (마이그레이션 구문)
ALTER TABLE public.users 
ADD COLUMN IF NOT EXISTS nickname VARCHAR(50),
ADD COLUMN IF NOT EXISTS postcode VARCHAR(20),
ADD COLUMN IF NOT EXISTS address TEXT,
ADD COLUMN IF NOT EXISTS address_detail TEXT;

-- RLS 비활성화 (익명 회원가입 및 로그인 저장 즉시 허용)
ALTER TABLE public.users DISABLE ROW LEVEL SECURITY;


-- 7. 학군 이사 시뮬레이션 보관함 테이블 (simulation_scraps)
-- 사용자가 '시뮬레이션 담기'를 실행한 학군 비교 분석 결과를 저장/동기화합니다.
CREATE TABLE IF NOT EXISTS public.simulation_scraps (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    region_a TEXT NOT NULL,
    region_b TEXT NOT NULL,
    name_a TEXT,
    name_b TEXT,
    sido_a TEXT,
    gugun_a TEXT,
    dong_a TEXT,
    sido_b TEXT,
    gugun_b TEXT,
    dong_b TEXT,
    school_type TEXT NOT NULL DEFAULT '중학교',
    price_a TEXT,
    price_b TEXT,
    price_save_text TEXT,
    score_a NUMERIC,
    score_b NUMERIC,
    percentile_a NUMERIC,
    percentile_b NUMERIC,
    memo TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

ALTER TABLE public.simulation_scraps ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access" ON public.simulation_scraps FOR SELECT USING (true);
CREATE POLICY "Allow public insert access" ON public.simulation_scraps FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update access" ON public.simulation_scraps FOR UPDATE USING (true);
CREATE POLICY "Allow public delete access" ON public.simulation_scraps FOR DELETE USING (true);

-- 7. 블로그 & 학군 칼럼 테이블 (blog_posts)
CREATE TABLE IF NOT EXISTS public.blog_posts (
    id TEXT PRIMARY KEY,
    slug TEXT UNIQUE,
    title TEXT NOT NULL,
    category VARCHAR(50) NOT NULL DEFAULT '학군 분석',        -- 카테고리 (학군 분석, 입시 정보, 학군지 부동산, 학교생활, 내신·성적관리, 진로·진학, 돌봄·방과후, 통학·안전, 교육정책·공시, 사교육·학원비, 학습법, 건강·생활습관, 서비스 소식)
    summary TEXT,
    content TEXT NOT NULL,
    thumbnail TEXT,
    images JSONB DEFAULT '[]'::jsonb,
    tags JSONB DEFAULT '[]'::jsonb,
    author VARCHAR(100) DEFAULT '학업여지도 리서치팀',
    author_role VARCHAR(100) DEFAULT '수석연구원',
    read_time VARCHAR(30) DEFAULT '4분',
    views INTEGER DEFAULT 0,
    likes INTEGER DEFAULT 0,
    is_published BOOLEAN DEFAULT true,
    related_schools JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 기존 blog_posts 테이블에 images 컬럼 마이그레이션
ALTER TABLE public.blog_posts ADD COLUMN IF NOT EXISTS images JSONB DEFAULT '[]'::jsonb;

CREATE INDEX IF NOT EXISTS idx_blog_posts_category ON public.blog_posts (category);
CREATE INDEX IF NOT EXISTS idx_blog_posts_created_at ON public.blog_posts (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_blog_posts_views ON public.blog_posts (views DESC);
CREATE INDEX IF NOT EXISTS idx_blog_posts_is_published ON public.blog_posts (is_published);
CREATE INDEX IF NOT EXISTS idx_blog_posts_tags ON public.blog_posts USING gin (tags);

ALTER TABLE public.blog_posts ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public can view published blog posts" ON public.blog_posts;
DROP POLICY IF EXISTS "Allow anon full access for blog management" ON public.blog_posts;

CREATE POLICY "Public can view published blog posts"
    ON public.blog_posts FOR SELECT USING (is_published = true OR auth.role() = 'authenticated');

CREATE POLICY "Allow anon full access for blog management"
    ON public.blog_posts FOR ALL USING (true) WITH CHECK (true);

GRANT ALL ON TABLE public.blog_posts TO anon;
GRANT ALL ON TABLE public.blog_posts TO authenticated;
GRANT ALL ON TABLE public.blog_posts TO service_role;



-- 8. 사업자 및 파트너스 학원 프로필 테이블 (business_partners)
-- 학원 상세 프로필, 대표 로고/썸네일 및 학원 시설 전경 갤러리 사진 정보를 관리합니다.
CREATE TABLE IF NOT EXISTS public.business_partners (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_number VARCHAR(20) NOT NULL UNIQUE,
    business_name VARCHAR(100) NOT NULL,
    representative_name VARCHAR(50) NOT NULL,
    type VARCHAR(20) NOT NULL DEFAULT 'academy' CHECK (type IN ('academy', 'real_estate')),
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    phone VARCHAR(20),
    address TEXT,
    address_detail TEXT,
    academy_profile JSONB DEFAULT '{}'::jsonb,
    -- academy_profile 내부 JSONB 구조:
    --   logo_url: TEXT (학원 대표 로고 또는 썸네일 이미지 URL)
    --   photos: JSONB Array (강의실, 자습실, 로비 등 시설 사진 URL 배열 / FREE: 0장, BASIC: 3장, PRO/TEAM: 최대 10장)
    --   headline: TEXT (학원 한 줄 소개)
    --   description: TEXT (학원 상세 소개글)
    --   subjects: TEXT[] / JSONB (대표 교육 과목)
    --   grades: TEXT[] / JSONB (교육 대상 학년)
    --   class_method: TEXT (지도 방식 및 특징)
    --   website_url / blog_url / instagram_url / kakao_url: TEXT (온라인 채널)
    --   membership_plan: VARCHAR(30) (현재 활성 멤버십 플랜: free | basic | pro | team)
    --   membership_plan_name: VARCHAR(50) (플랜 표시 명칭: 학원 FREE | 학원 BASIC | 학원 PRO | 학원 TEAM)
    --   is_premium: BOOLEAN (유료 프리미엄 구독 활성 여부)
    real_estate_profile JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- RLS 정책 설정
ALTER TABLE public.business_partners ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access for business_partners" ON public.business_partners FOR SELECT USING (true);
CREATE POLICY "Allow anon full access for business_partners" ON public.business_partners FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.business_partners TO anon;
GRANT ALL ON TABLE public.business_partners TO authenticated;
GRANT ALL ON TABLE public.business_partners TO service_role;



-- 9. 사업자 유료 구독 관리 테이블 (subscriptions)
-- 관리자 직권 구독 변경 및 실제 결제 플로우에서 생성/동기화되는 구독 상태를 관리합니다.
CREATE TABLE IF NOT EXISTS public.subscriptions (
    id VARCHAR(50) PRIMARY KEY, -- 예: sub_1793517706455_adm
    business_id UUID REFERENCES public.business_partners(id) ON DELETE CASCADE,
    business_number VARCHAR(20) NOT NULL,
    plan_id VARCHAR(50) NOT NULL, -- academy_basic | academy_pro | academy_team | free | realestate_basic | realestate_premium
    plan_name VARCHAR(100) NOT NULL, -- 학원 BASIC | 학원 PRO | 학원 TEAM 등
    status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'canceled', 'expired', 'free')),
    started_at TIMESTAMPTZ DEFAULT NOW(),
    expires_at TIMESTAMPTZ, -- 구독 종료/갱신 예정 일시 (보통 시작일로부터 30일)
    billing_cycle VARCHAR(20) DEFAULT 'monthly',
    price INTEGER NOT NULL DEFAULT 0,
    created_by VARCHAR(50) DEFAULT 'user', -- 'user' (사용자 결제) | 'admin' (관리자 직권 변경)
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access for subscriptions" ON public.subscriptions FOR SELECT USING (true);
CREATE POLICY "Allow anon full access for subscriptions" ON public.subscriptions FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.subscriptions TO anon;
GRANT ALL ON TABLE public.subscriptions TO authenticated;
GRANT ALL ON TABLE public.subscriptions TO service_role;



-- 10. 결제 내역 및 트랜잭션 기록 테이블 (partner_payments)
-- 실제 사용자 결제 및 관리자 직권 유료 구독 변경 시 실제 결제와 동일하게 생성되는 결제 트랜잭션 기록입니다.
CREATE TABLE IF NOT EXISTS public.partner_payments (
    id VARCHAR(50) PRIMARY KEY, -- 예: pay_1793517706571_3nig
    subscription_id VARCHAR(50) REFERENCES public.subscriptions(id) ON DELETE SET NULL,
    business_id UUID REFERENCES public.business_partners(id) ON DELETE CASCADE,
    business_number VARCHAR(20) NOT NULL,
    amount INTEGER NOT NULL DEFAULT 0,
    currency VARCHAR(10) DEFAULT 'KRW',
    payment_method VARCHAR(50) DEFAULT 'admin_grant', -- card | transfer | admin_grant (관리자 직권 부여)
    status VARCHAR(20) NOT NULL DEFAULT 'paid' CHECK (status IN ('paid', 'failed', 'refunded', 'free_change')),
    plan_name VARCHAR(100) NOT NULL,
    memo TEXT, -- 관리자 변경 사유 또는 결제 메모
    paid_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE public.partner_payments ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access for partner_payments" ON public.partner_payments FOR SELECT USING (true);
CREATE POLICY "Allow anon full access for partner_payments" ON public.partner_payments FOR ALL USING (true) WITH CHECK (true);
GRANT ALL ON TABLE public.partner_payments TO anon;
GRANT ALL ON TABLE public.partner_payments TO authenticated;
GRANT ALL ON TABLE public.partner_payments TO service_role;


-- 11. business_partners.academy_profile (JSONB) 내 지도 노출 학원 매칭 및 정보 동기화 필드 정의 (TC-027)
-- 비즈니스에서 등록한 학원 상세 프로필(targetAcademyName, address)이 실제 지도에 노출되는 학원과 일치할 경우
-- 사용자 확인을 거쳐 academy_profile JSONB 내에 아래 필드가 함께 저장·동기화됩니다:
--   mapVerified: BOOLEAN (해당 학원 일치 여부 사용자 확인 완료 상태)
--   matchedPlaceId: VARCHAR (매칭된 지도 장소 ID)
--   matchedPlaceName: VARCHAR (매칭된 지도 노출 학원명)
--   matchedAddress: VARCHAR (매칭된 지도 노출 주소)


-- =========================================================================
-- 17. 블로그/학원 업로드 이미지 서버리스 영구 저장 정책 (2026-11-05)
-- =========================================================================
-- Vercel 서버리스 환경(읽기 전용 파일시스템 EROFS)에서도 이미지 업로드 및 노출이 정상 작동하고
-- `blog_posts` 테이블에 불필요한 임시저장(에셋) 행이 생성되지 않도록,
-- 업로드된 이미지 데이터(`dataUrl`)는 각 게시글의 `blog_posts.images` (JSONB 배열) 내부에 함께 저장하며
-- 서버 메모리 캐시 및 `/api/blog/image/:filename`(`blog_posts.images` JSONB 조회 포함)을 통해 서빙합니다.


-- =========================================================================
-- 18. 프리미엄 학원 타깃 학교 1곳 선택 + 학교당 최대 3구좌 제한 + 확장 옵션 정책 (2026-11-05)
-- =========================================================================
-- `partner_businesses.profile_data -> academyProfile` (JSONB) 내 저장 필드:
--   targetSchools: JSONB Array (프리미엄 광고 노출 대상 학교명 배열, 기본 1개교 + 확장 옵션 선택 학교)
--   primaryTargetSchool: VARCHAR (대표 타깃 학교 1곳)
--   extraSchoolSlots: INTEGER (확장 옵션으로 추가 선택한 학교 구좌 수, 기본 0)
--   paymentHistory: JSONB Array (유료 멤버십 결제, 타깃 학교/확장구좌 변경, 해지 등 누적 결제 이력 배열)
-- 학교별 최대 프리미엄 구좌 수(`MAX_PREMIUM_SLOTS_PER_SCHOOL = 3`)를 서버와 클라이언트에서 검증하며,
-- `partner_subscriptions` 테이블과 병합하여 `GET /api/business/payment-history`에서 결제 이력을 제공합니다.


-- =========================================================================
-- 19. 주택 공공데이터 행정구역 개편(인천 제물포구 통합코드 28125) 연동 정책 (2026-11-06)
-- =========================================================================
-- 국토교통부 건축HUB 표제부 API 및 실거래가 시스템에서 인천 중구(28110)와 동구(28140)가
-- 제물포구 신설에 따라 통합 코드인 `28125`로 이전/관리됨에 따라 아래 데이터 매핑 정책을 적용합니다:
-- 1) `lawd_code_map.json`: "인천광역시" 내 "동구"("28140"), "중구"("28110"), "제물포구"("28125") 매핑
-- 2) API 호출 라우팅: 동구(28140) 또는 중구(28110) 조회 시 공공 API 호출은 `28125`로 연계 호출
-- 3) 관할 법정동 자동 분류:
--    - 동구 관할 법정동: 만석동, 화수동, 송현동, 화평동, 창영동, 금곡동, 송림동
--    - 중구 관할 법정동: 신포동, 신흥동1~3가, 선린동, 북성동1~3가, 항동1~7가, 중산동, 운서동, 운남동, 운북동, 을왕동, 남북동, 덕교동, 무의동, 유동, 율목동, 도원동, 내동, 경동, 용동, 인현동, 전동, 송월동1~3가 등
-- 4) PNU 매칭: 19자리 필지번호 매칭 시 `28125`와 `28140`/`28110` 상호 호환 변환을 지원
-- 5) 파일 분할 저장: 인천 동구는 `src/data/realestate/28140.json`에 저장되어 관리자/지도의 동구 필터와 일치 유지


-- =========================================================================
-- 20. 알림 테이블 (notifications) 정의 및 RLS 정책 (2026-11-23)
-- =========================================================================
-- 사이트 내 중요 이벤트(파트너 승인, 반려, 회원가입 완료, 공지사항) 알림을 저장하고
-- 회원 서비스(마이페이지) 및 파트너 센터 상단 알림 센터에 실시간 노출합니다.

CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID,
    email VARCHAR(255),
    type VARCHAR(50) NOT NULL, -- 'business_approved' | 'business_rejected' | 'signup_welcome' | 'notice'
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    reason TEXT,
    link VARCHAR(255),
    is_read BOOLEAN DEFAULT false,
    send_notification BOOLEAN DEFAULT true, -- 공지 등록 시 회원 알림(알림함/뱃지) 발송 여부 (true: 발송, false: 미발송)
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_notifications_email ON public.notifications(email);
CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON public.notifications(user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_type ON public.notifications(type);
CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON public.notifications(created_at DESC);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access for notifications" ON public.notifications FOR SELECT USING (true);
CREATE POLICY "Allow public insert access for notifications" ON public.notifications FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update access for notifications" ON public.notifications FOR UPDATE USING (true);
GRANT ALL ON TABLE public.notifications TO anon;
GRANT ALL ON TABLE public.notifications TO authenticated;
GRANT ALL ON TABLE public.notifications TO service_role;

-- ==============================================================================
-- 15. 성과 분석 및 학원/비즈니스 통계 이벤트 테이블 (analytics_events)
-- ==============================================================================
-- 학원 핀 클릭, 상세 프로필 오픈 조회수, 주택/단지 핀 클릭 및 상세 조회수, 광고 노출, 전화/웹사이트 클릭 등의 실시간 성과 추적
CREATE TABLE IF NOT EXISTS public.analytics_events (
    id VARCHAR(100) PRIMARY KEY,
    business_id VARCHAR(100), -- 매핑된 사업자 ID (biz_xxx, 미매핑 시 NULL)
    academy_name VARCHAR(200), -- 학원명/상호명 또는 주택·단지명
    event_type VARCHAR(50) NOT NULL, -- 'pin_click' | 'profile_view' | 'detail_view' | 'housing_pin_click' | 'housing_view' | 'housing_detail_view' | 'premium_impression' | 'phone_click' | 'contact_click' | 'website_click'
    metadata JSONB DEFAULT '{}'::jsonb, -- 부가 정보 (place_id, address, dong, sigungu, category, lat, lng 등)
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_analytics_business_id ON public.analytics_events(business_id);
CREATE INDEX IF NOT EXISTS idx_analytics_academy_name ON public.analytics_events(academy_name);
CREATE INDEX IF NOT EXISTS idx_analytics_event_type ON public.analytics_events(event_type);
CREATE INDEX IF NOT EXISTS idx_analytics_created_at ON public.analytics_events(created_at DESC);

ALTER TABLE public.analytics_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access for analytics_events" ON public.analytics_events FOR SELECT USING (true);
CREATE POLICY "Allow public insert access for analytics_events" ON public.analytics_events FOR INSERT WITH CHECK (true);
GRANT ALL ON TABLE public.analytics_events TO anon;
GRANT ALL ON TABLE public.analytics_events TO authenticated;
GRANT ALL ON TABLE public.analytics_events TO service_role;

-- ==============================================================================
-- 16. 파트너 관심 등록 회원 테이블 (partner_favorites)
-- ==============================================================================
-- 회원이 학원 또는 주택을 '관심리스트'에 등록했을 때 어떤 회원이 관심을 표현했는지 파트너 콘솔에 표시하기 위한 데이터 테이블
CREATE TABLE IF NOT EXISTS public.partner_favorites (
    id VARCHAR(100) PRIMARY KEY,
    business_id VARCHAR(100), -- 매핑된 파트너 사업자 ID (biz_xxx, 미매핑 시 NULL)
    target_type VARCHAR(50) NOT NULL, -- 'academy' | 'housing'
    target_name VARCHAR(200) NOT NULL, -- 학원명 또는 주택단지명
    user_id VARCHAR(100), -- 회원 고유 ID
    user_name VARCHAR(100), -- 회원 이름/닉네임
    user_email VARCHAR(150), -- 회원 이메일
    user_phone VARCHAR(50), -- 회원 연락처
    child_grade VARCHAR(50), -- 자녀 학년 정보
    user_address TEXT, -- 회원 거주지 주소
    status VARCHAR(20) DEFAULT 'active', -- 'active' (관심 등록 중) | 'cancelled' (해제)
    metadata JSONB DEFAULT '{}'::jsonb, -- 주소, 좌표, 가격대, 전용면적 등
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_partner_fav_business_id ON public.partner_favorites(business_id);
CREATE INDEX IF NOT EXISTS idx_partner_fav_target_name ON public.partner_favorites(target_name);
CREATE INDEX IF NOT EXISTS idx_partner_fav_user_id ON public.partner_favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_partner_fav_created_at ON public.partner_favorites(created_at DESC);

ALTER TABLE public.partner_favorites ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read access for partner_favorites" ON public.partner_favorites FOR SELECT USING (true);
CREATE POLICY "Allow public insert access for partner_favorites" ON public.partner_favorites FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update access for partner_favorites" ON public.partner_favorites FOR UPDATE USING (true);
GRANT ALL ON TABLE public.partner_favorites TO anon;
GRANT ALL ON TABLE public.partner_favorites TO authenticated;
GRANT ALL ON TABLE public.partner_favorites TO service_role;

-- ==============================================================================
-- 17. 파트너 타깃 학교 반경 학부모 홍보글 및 수신 설정 데이터 규격 (2026-12-01)
-- ==============================================================================
-- 1) public.notifications.type 확장:
--    - 'partner_promo': 승인된 PRO/PREMIUM/TEAM 파트너가 지정 학교 반경(500m/1km/2km) 내 학부모에게 발송한 홍보글 알림
--    - reason 컬럼: 제공 혜택(benefitTag) 또는 타깃 학교·반경 요약 문자열 저장 (AI 전단지 이미지 첨부 시 '||FLYER:/uploads/academy/...' 직렬화 병합 저장 후 조회 API에서 reason / flyerImageUrl 분리 반환)
--    - link 컬럼: 지도 내 해당 학원/파트너 위치 딥링크 (/?lat=...&lng=...&name=...&academy=...&autoClick=1)
-- 2) Vercel 서버리스 환경 영속화를 위해 public.blog_posts 테이블 내 시스템 에셋(category='__asset__', is_published=false) 병행 사용:
--    - id = 'asset_notification_prefs': 학부모 회원별 알림 수신 설정 JSON ({ [email]: { schoolNoticeEnabled, academyPromoEnabled, updatedAt } })
--    - id = 'asset_partner_promos': 파트너별 홍보글 발송 이력 JSON 배열 (일일 3회 발송 제한 검증 및 이력 조회용)
-- 3) public.analytics_events.event_type 확장:
--    - 'promo_sent': 파트너가 타깃 학교 반경 내 학부모 홍보글을 발송했을 때 기록되는 성과 이벤트

-- ==============================================================================
-- 18. 학원 파트너 강좌 / 반 편성 관리 데이터 규격 (2026-12-02)
-- ==============================================================================
-- 별도 테이블 생성 없이 public.partner_businesses.profile_data JSONB 내부의 academyProfile.courses 배열로 저장·조회
-- 각 강좌 객체 구조:
--   {
--     id: 'crs_...',              -- 강좌 고유 ID
--     name: VARCHAR(60),          -- 강좌 / 반 명칭
--     subject: VARCHAR(30),       -- 과목 (수학, 영어 등)
--     targetGrade: VARCHAR(30),   -- 대상 학년 (초등, 중등, 고등, 전학년)
--     level: VARCHAR(30),         -- 반 성격 (정규반, 심화반 등)
--     scheduleDays: STRING[],     -- 수업 요일 배열 (['월','수','금'])
--     scheduleTime: VARCHAR(40),  -- 수업 시간 ('16:30 ~ 18:30')
--     teacherName: VARCHAR(30),   -- 담당 강사명
--     capacity: INT,              -- 정원 (1~200)
--     enrolled: INT,              -- 현재 등록 원생 수 (0~capacity)
--     monthlyFee: INT,            -- 월 수강료(원)
--     status: VARCHAR(20),        -- 'recruiting' | 'closing_soon' | 'upcoming' | 'closed'
--     isVisible: BOOLEAN,         -- 학업여지도 지도 학원 상세 화면 노출 여부
--     description: TEXT,          -- 커리큘럼 / 반 특징 안내
--     createdAt, updatedAt
--   }

-- ==============================================================================
-- 19. 학부모 리뷰 답글 · 수강료 및 할인 설정 데이터 규격 (2026-12-02)
-- ==============================================================================
-- 1) 학부모 리뷰 공식 답글 (public.partner_businesses.profile_data.academyProfile.reviewReplies):
--    - { [reviewId]: { reviewId, replyText, authorName, updatedAt } } 형태로 저장
--    - GET /api/reviews 조회 시 해당 academy_reviews row에 partnerReply 객체로 병합 반환
-- 2) 수강료 및 할인 설정 (public.partner_businesses.profile_data.academyProfile.tuitionSettings):
--    - {
--        baseNote: TEXT,          -- 수강료·교재비 공통 안내
--        tuitionItems: [{ id, title, subject, targetGrade, sessionsPerWeek, monthlyFee, materialFee, note }],
--        discounts: [{ id, title, discountType('percent'|'amount'), value, condition, isActive }],
--        updatedAt
--      }

-- ==============================================================================
-- 20. 파트너 1:1 상담 문의 관리 영속화 및 답변 알림 규격 (2026-12-02)
-- ==============================================================================
-- 1) Vercel 서버리스 환경 영속화: public.blog_posts 시스템 에셋(id='asset_partner_inquiries', category='__asset__', is_published=false) + 로컬 inquiries.json 이중 동기화
-- 2) 문의 레코드 확장 필드:
--    - parentEmail, userId: 로그인 학부모 접수 시 자동 저장되어 파트너 답변 시 알림 매칭에 사용
--    - status: 'new'(미확인 신규) | 'contacted'(상담 진행 중) | 'resolved'(상담 완료)
--    - partnerMemo: 파트너 비공개 내부 상담 메모
--    - replyText, repliedAt: 학부모 공식 답변 내용 및 답변 시각
-- 3) public.notifications.type 확장:
--    - 'inquiry_reply': 파트너가 1:1 상담 문의 답변을 발송했을 때 학부모 알림함으로 전달되는 알림 (reason에 원래 문의 요약 저장)

-- ==============================================================================
-- 21. 학교알리미(schoolinfo.go.kr) Open API Key 및 2026년 4월 공시 과목 평균 규격 (2026-12-09)
-- ==============================================================================
-- 1) API 키 이중 영속화: 로컬 config.json(schoolinfo_api_key) + public.blog_posts 시스템 에셋(id='asset_schoolinfo_api_key', category='__asset__', is_published=false)
-- 2) schools_seoul.json 과목 평균 업데이트 필드 (POST /api/admin/collect-schoolinfo-subjects):
--    - subjects.korean / english / math: { avg: NUMBER, dist: [A, B, C, D+E] } (학교알리미 apiType=09 pbanYr=2026 실측 공시 기준)
--    - disclosure_ym: '2026.04', subjects_source: '학교알리미(schoolinfo.go.kr) 2026년 4월 정기공시'

-- ==============================================================================
-- 22. 교육 지원금 · 바우처 안내 데이터 규격 (2026-12-21)
-- ==============================================================================
-- 1) 이중 영속화: 로컬 data/edu_subsidies.json + public.blog_posts 시스템 에셋(id='asset_edu_subsidies', category='__asset__', is_published=false)
-- 2) 지원금 레코드 필드:
--    - id: VARCHAR(100)            -- 지원금 고유 ID (예: 'sub_edu_voucher_seoul')
--    - title: VARCHAR(120)         -- 지원금 명칭 (예: '교육급여 바우처')
--    - provider: VARCHAR(100)      -- 주관 기관 (예: '서울시교육청')
--    - regionSido: VARCHAR(30)     -- 대상 시도 ('서울', '전국' 등)
--    - targetGrades: STRING[]      -- 대상 학교급 (['elementary', 'middle', 'high'])
--    - incomeCriteria: TEXT        -- 소득/자격 요건 (예: '기준 중위소득 50% 이하 가구')
--    - benefits: JSONB             -- 학교급별 지급액 ({ elementary, middle, high })
--    - benefitCycle: VARCHAR(60)   -- 지급 주기/방식 ('연 1회 지급' 등)
--    - applyStart, applyEnd: DATE  -- 신청 시작일 / 마감일 (YYYY-MM-DD)
--    - useEnd: DATE                -- 바우처 사용 마감일 (YYYY-MM-DD)
--    - onsiteStart, onsiteEnd: DATE, onsiteNotice: TEXT -- 현장 접수 기간 및 안내 문구
--    - documents: TEXT             -- 구비서류 및 신청 방법 안내
--    - applyUrl: TEXT              -- 공식 신청 사이트 URL
--    - isActive: BOOLEAN, priority: INT
-- 3) 조회 API: GET /api/subsidies (?sido=&grade=&includeExpired=1) -> KST 기준 만료 자동 제외 및 현장접수 활성 여부(isOnsiteOpen)·잔여일(daysLeft)·syncMeta 반환
-- 4) 주 1회(7일) 자동 갱신 및 만료 정리:
--    - 메타 파일: data/edu_subsidies_meta.json (cycle: 'weekly', intervalDays: 7, lastSyncedAt, nextSyncAt, source, activeCount, expiredDeactivatedCount)
--    - 실행 방식: 로컬 서버 기동 10초 후 + setInterval(7일) / Vercel 서버리스는 GET /api/subsidies 요청 시 7일 경과 여부 확인 후 지연 실행
--    - 외부 API 연동: MOIS_SUBSIDY_API_KEY(보조금24 공공데이터 API) 환경변수 설정 시 교육 지원금 자동 병합, 미설정 시 기본 지원금 보강 및 마감 후 30일 경과 항목 자동 비활성화
--    - 수동 동기화 API: POST /api/admin/subsidies/sync (관리자 인증 필요)







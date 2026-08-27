-- VITA:NEXUS 더미 데이터 (발표용)
-- 실행: docker exec -i lecturedb mariadb -u manager -p"$DB_PASSWORD" lecture_db < init-db/02_dummy_data.sql

-- ============================================
-- 1. 사용자 (비밀번호: BCrypt "password1234")
-- ============================================
INSERT IGNORE INTO
    users (
        email,
        password,
        name,
        role,
        created_at,
        updated_at
    )
VALUES (
        'admin@vitanexus.com',
        '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HZWzG3YB1tlRy.fqvM/BG',
        '김영양',
        'INSTRUCTOR',
        NOW(),
        NOW()
    ),
    (
        'kim@example.com',
        '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HZWzG3YB1tlRy.fqvM/BG',
        '김민수',
        'STUDENT',
        NOW(),
        NOW()
    ),
    (
        'lee@example.com',
        '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HZWzG3YB1tlRy.fqvM/BG',
        '이서연',
        'STUDENT',
        NOW(),
        NOW()
    ),
    (
        'park@example.com',
        '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HZWzG3YB1tlRy.fqvM/BG',
        '박지훈',
        'STUDENT',
        NOW(),
        NOW()
    ),
    (
        'choi@example.com',
        '$2a$10$dXJ3SW6G7P50lGmMkkmwe.20cQQubK3.HZWzG3YB1tlRy.fqvM/BG',
        '최유진',
        'STUDENT',
        NOW(),
        NOW()
    );

SET
    @admin_id = (
        SELECT id
        FROM users
        WHERE
            email = 'admin@vitanexus.com'
    );

SET
    @kim_id = (
        SELECT id
        FROM users
        WHERE
            email = 'kim@example.com'
    );

SET
    @lee_id = (
        SELECT id
        FROM users
        WHERE
            email = 'lee@example.com'
    );

SET
    @park_id = (
        SELECT id
        FROM users
        WHERE
            email = 'park@example.com'
    );

SET
    @choi_id = (
        SELECT id
        FROM users
        WHERE
            email = 'choi@example.com'
    );

-- ============================================
-- 2. 영양제 상품 (카테고리별 13개)
-- ============================================
INSERT IGNORE INTO
    courses (
        title,
        description,
        category,
        price,
        instructor_id,
        enrollment_count,
        status,
        created_at,
        updated_at
    )
VALUES (
        '루테인 포뮬러 20',
        '마리골드 꽃 추출 루테인 20mg + 지아잔틴 4mg. 블루라이트 차단.',
        'BACKEND',
        29900.00,
        @admin_id,
        47,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '빌베리 아이케어 플러스',
        '북유럽산 빌베리 추출물 160mg + 비타민A. 눈 피로도 개선.',
        'BACKEND',
        24900.00,
        @admin_id,
        31,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '밀크씨슬 골드',
        '실리마린 130mg. 간 세포 보호 및 재생 지원.',
        'FRONTEND',
        19900.00,
        @admin_id,
        62,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '오메가3 트리플',
        'EPA 600mg + DHA 400mg. rTG 형태 흡수율 극대화.',
        'FRONTEND',
        34900.00,
        @admin_id,
        55,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '칼슘 마그네슘 D',
        '칼슘 500mg + 마그네슘 250mg + 비타민D 1000IU.',
        'DEVOPS',
        15900.00,
        @admin_id,
        38,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        'MSM 관절 포뮬러',
        'MSM 1500mg + 글루코사민 + 콘드로이틴. 관절 연골 건강.',
        'DEVOPS',
        27900.00,
        @admin_id,
        22,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '멀티비타민 데일리',
        '13종 비타민 + 10종 미네랄. 하루 한 알로 기초 영양 완성.',
        'DATA_SCIENCE',
        12900.00,
        @admin_id,
        89,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '프로폴리스 1000',
        '브라질산 그린 프로폴리스 1000mg. 면역력 강화 + 항산화.',
        'DATA_SCIENCE',
        22900.00,
        @admin_id,
        41,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '비타민B 컴플렉스',
        '활성형 비타민B군 8종. 에너지 대사 및 피로 회복.',
        'MOBILE',
        9900.00,
        @admin_id,
        73,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '아연 셀레늄 포뮬러',
        '아연 15mg + 셀레늄 50mcg. 면역 기능과 항산화.',
        'MOBILE',
        11900.00,
        @admin_id,
        28,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '프로폴리스 스프레이',
        '천연 프로폴리스 + 감초 추출물. 목 건강 관리.',
        'SECURITY',
        16900.00,
        @admin_id,
        35,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '유산균 프로바이오틱스 19',
        '19종 혼합 유산균 100억 CFU + 프리바이오틱스.',
        'DATABASE',
        21900.00,
        @admin_id,
        58,
        'ACTIVE',
        NOW(),
        NOW()
    ),
    (
        '데일리 밸런스 팩',
        '기초 비타민 + 오메가3 + 유산균 세트.',
        'OTHER',
        39900.00,
        @admin_id,
        44,
        'ACTIVE',
        NOW(),
        NOW()
    );

-- ============================================
-- 3. 구독 (enrollments)
-- ============================================
SET
    @p1 = (
        SELECT id
        FROM courses
        WHERE
            title = '루테인 포뮬러 20'
        LIMIT 1
    );

SET @p2 = ( SELECT id FROM courses WHERE title = '밀크씨슬 골드' LIMIT 1 );

SET @p3 = ( SELECT id FROM courses WHERE title = '멀티비타민 데일리' LIMIT 1 );

SET @p4 = ( SELECT id FROM courses WHERE title = '칼슘 마그네슘 D' LIMIT 1 );

SET @p5 = ( SELECT id FROM courses WHERE title = '오메가3 트리플' LIMIT 1 );

SET
    @p6 = (
        SELECT id
        FROM courses
        WHERE
            title = '유산균 프로바이오틱스 19'
        LIMIT 1
    );

SET @p7 = ( SELECT id FROM courses WHERE title = '비타민B 컴플렉스' LIMIT 1 );

SET
    @p8 = (
        SELECT id
        FROM courses
        WHERE
            title = '프로폴리스 1000'
        LIMIT 1
    );

INSERT IGNORE INTO
    enrollments (
        user_id,
        course_id,
        status,
        created_at,
        updated_at
    )
VALUES (
        @kim_id,
        @p1,
        'ACTIVE',
        NOW() - INTERVAL 14 DAY,
        NOW() - INTERVAL 14 DAY
    ),
    (
        @kim_id,
        @p3,
        'ACTIVE',
        NOW() - INTERVAL 7 DAY,
        NOW() - INTERVAL 7 DAY
    ),
    (
        @kim_id,
        @p5,
        'ACTIVE',
        NOW() - INTERVAL 3 DAY,
        NOW() - INTERVAL 3 DAY
    ),
    (
        @lee_id,
        @p2,
        'ACTIVE',
        NOW() - INTERVAL 10 DAY,
        NOW() - INTERVAL 10 DAY
    ),
    (
        @lee_id,
        @p6,
        'ACTIVE',
        NOW() - INTERVAL 5 DAY,
        NOW() - INTERVAL 5 DAY
    ),
    (
        @park_id,
        @p4,
        'ACTIVE',
        NOW() - INTERVAL 12 DAY,
        NOW() - INTERVAL 12 DAY
    ),
    (
        @park_id,
        @p7,
        'PENDING',
        NOW(),
        NOW()
    ),
    (
        @choi_id,
        @p3,
        'ACTIVE',
        NOW() - INTERVAL 8 DAY,
        NOW() - INTERVAL 8 DAY
    ),
    (
        @choi_id,
        @p8,
        'ACTIVE',
        NOW() - INTERVAL 2 DAY,
        NOW() - INTERVAL 2 DAY
    );

-- ============================================
-- 4. 결제 (payments)
-- ============================================
INSERT IGNORE INTO
    payments (
        user_id,
        course_id,
        amount,
        status,
        transaction_id,
        created_at,
        updated_at
    )
VALUES (
        @kim_id,
        @p1,
        29900.00,
        'COMPLETED',
        CONCAT('TXN-', UUID_SHORT()),
        NOW() - INTERVAL 14 DAY,
        NOW() - INTERVAL 14 DAY
    ),
    (
        @kim_id,
        @p3,
        12900.00,
        'COMPLETED',
        CONCAT('TXN-', UUID_SHORT()),
        NOW() - INTERVAL 7 DAY,
        NOW() - INTERVAL 7 DAY
    ),
    (
        @kim_id,
        @p5,
        34900.00,
        'COMPLETED',
        CONCAT('TXN-', UUID_SHORT()),
        NOW() - INTERVAL 3 DAY,
        NOW() - INTERVAL 3 DAY
    ),
    (
        @lee_id,
        @p2,
        19900.00,
        'COMPLETED',
        CONCAT('TXN-', UUID_SHORT()),
        NOW() - INTERVAL 10 DAY,
        NOW() - INTERVAL 10 DAY
    ),
    (
        @lee_id,
        @p6,
        21900.00,
        'COMPLETED',
        CONCAT('TXN-', UUID_SHORT()),
        NOW() - INTERVAL 5 DAY,
        NOW() - INTERVAL 5 DAY
    ),
    (
        @park_id,
        @p4,
        15900.00,
        'COMPLETED',
        CONCAT('TXN-', UUID_SHORT()),
        NOW() - INTERVAL 12 DAY,
        NOW() - INTERVAL 12 DAY
    ),
    (
        @park_id,
        @p7,
        9900.00,
        'PENDING',
        CONCAT('TXN-', UUID_SHORT()),
        NOW(),
        NOW()
    ),
    (
        @choi_id,
        @p3,
        12900.00,
        'COMPLETED',
        CONCAT('TXN-', UUID_SHORT()),
        NOW() - INTERVAL 8 DAY,
        NOW() - INTERVAL 8 DAY
    ),
    (
        @choi_id,
        @p8,
        22900.00,
        'COMPLETED',
        CONCAT('TXN-', UUID_SHORT()),
        NOW() - INTERVAL 2 DAY,
        NOW() - INTERVAL 2 DAY
    );

SELECT '=== 더미 데이터 삽입 완료 ===' AS result;

SELECT CONCAT(COUNT(*), '명') AS 사용자수 FROM users;

SELECT CONCAT(COUNT(*), '개') AS 상품수 FROM courses;

SELECT CONCAT(COUNT(*), '건') AS 구독수 FROM enrollments;

SELECT CONCAT(COUNT(*), '건') AS 결제수 FROM payments;
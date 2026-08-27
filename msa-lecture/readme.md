# The following practice code is intended for educational purposes only. For contact : audit@korea.ac.kr, Sungryel Lim Ph.D

# This practice code is not a completed commercial version but has been developed for educational purposes; supplementation is required depending on the deployment objective for use as a commercial service.

# 프로젝트 개요

## 프로젝트명

AI 맞춤 영양제 구독 플랫폼

## 프로젝트 수행 기간

2026.08.10 ~ 2026.08.11

## 진행 형태

팀 프로젝트

## 프로젝트 소개

교수자가 제공한 기본 서비스를 팀의 아이디어에 맞게 재기획하고 기능을 확장한 프로젝트입니다. 마이크로서비스 아키텍처(MSA)를 기반으로 건강기능식품 맞춤 추천 및 구독 서비스로 발전시켰습니다. 사용자 인증과 회원 관리, 상품 조회, 구독 및 결제, 개인별 추천 기능을 각각의 서비스로 분리하고 API Gateway와 Eureka를 통해 서비스 간 통신 및 등록을 관리했습니다.

## 주요 구성

- `user-service`: 회원가입 및 사용자 정보 관리
- `auth-server`: OAuth2 기반 인증 및 토큰 발급
- `course-service`: 건강기능식품 상품 등록 및 조회
- `enrollment-service`: 상품 구독 관리
- `payment-service`: 결제 처리
- `recommend-service`: 사용자 관심사 기반 상품 추천
- `api-gateway`: 외부 요청 라우팅 및 인증 토큰 전달
- `eureka-server`: 마이크로서비스 등록 및 서비스 탐색
- `vue-frontend`: Vue 기반 사용자 화면

## 프로젝트 업로드

포트폴리오 정리를 위해 프로젝트 종료 후 GitHub에 업로드했습니다.

## 담당 역할 및 기여

### 서비스 기획

- 팀 프로젝트 주제 선정
- 영양제 시장의 특성과 동향 조사
- 기존 영양제 기업의 서비스 및 사업 구조 분석
- 경쟁 서비스의 주요 기능과 차별점 비교
- 분석 결과를 팀에 공유하고 서비스 방향 설정에 참여

## 프로젝트 성과

- 기존 서비스를 AI 맞춤 영양제 구독 플랫폼으로 재기획
- 영양제 시장과 경쟁 서비스 분석을 바탕으로 서비스 방향 설정
- 팀의 아이디어를 구체적인 서비스 기획으로 발전시키는 경험 습득

# 전체 백엔드 기동 순서 (depends_on 기반)

MariaDB / Kafka (인프라)
→ Eureka (서비스 등록)
→ Auth Server (인증)
→ API Gateway + 4개 서비스
→ Recommend Service

# 공통 이미지 파일 로드 (API Gateway, Auth Server)

docker load -i infra-images.tar

# msa-lecture/auth-server:1.0 등 태그 확인

docker images

## 프로젝트 루트에서 (초기 트러블슈팅/리빌드 고려, 캐시 없이 빌드, 컨테이너는 묶어서 백그라운드로 실행)

docker compose build --no-cache
docker compose up -d

## 또는 한줄로

docker compose build --no-cache && docker compose up -d

# 로그 확인

## 전체 로그 한번에 보기

docker compose logs -f

## 또는 개별 컨테이너 로그 보기

docker compose logs -f [서비스명]

docker compose logs -f mariadb
docker compose logs -f kafka
docker compose logs -f eureka-server
docker compose logs -f auth-server
docker compose logs -f api-gateway
docker compose logs -f user-service
docker compose logs -f course-service
docker compose logs -f enrollment-service
docker compose logs -f payment-service
docker compose logs -f recommend-service

# 전체 종료 (또는 컨테이너 빌드 중, 실패 시에 기존 컨테이너 정리)

docker compose down

# 서버 기동 상태 확인

http://localhost:8761/

# 프론트엔드 실행

## 로컬 실행 방법

cd vue-frontend
npm install
npm run dev

## 브라우저에서 접속

http://localhost:3000

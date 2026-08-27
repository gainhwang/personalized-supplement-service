<template>
  <div class="page-wrapper">
    <AppHeader />

    <main v-if="product" class="detail-page">
      <div class="breadcrumb"><router-link to="/courses">제품 찾기</router-link><span>/</span><em>{{ product.category }}</em></div>
      <section class="product-detail">
        <div class="product-gallery" :style="{ '--accent': product.accent, '--soft': product.softColor }">
          <span class="gallery-code">{{ product.categoryCode }} CARE · DAILY FORMULA</span>
          <div class="hero-bottle"><i></i><div><small>VITA:NEXUS</small><strong>{{ product.categoryCode }}</strong><span>{{ product.ingredient }}</span></div></div>
          <div class="gallery-shadow"></div>
          <span class="gallery-note">PERSONAL WELLNESS<br>FORMULATED FOR YOUR DAY</span>
        </div>

        <div class="product-info fade-in-up">
          <span class="category-label">{{ product.category }} / {{ product.categoryCode }}</span>
          <h1>{{ product.title }}</h1>
          <p class="benefit">{{ product.benefit }}</p>
          <div class="ingredient-box"><span>KEY INGREDIENTS</span><strong>{{ product.ingredient }}</strong></div>
          <div class="meta-row"><span>등록 관리자</span><strong>{{ product.partnerName }}</strong></div>
          <div class="meta-row"><span>누적 선택</span><strong>{{ displayEnrollmentCount }}명</strong></div>
          <div class="price-row"><span>구독료</span><strong>₩{{ displayPrice }}/월</strong></div>

          <button class="buy-button" @click="handlePrimaryAction" :disabled="buttonDisabled">
            <span v-if="enrolling">처리 중...</span><span v-else>{{ buttonLabel }}</span>
          </button>
          <p class="helper-text">{{ helperText }}</p>
          <p v-if="enrollError" class="error-msg">{{ enrollError }}</p>

          <div class="service-notes"><span>✓ 무료 배송</span><span>✓ 안전한 결제</span><span>✓ 관심사 기반 추천 반영</span></div>
        </div>
      </section>

      <section class="story-section">
        <span>WHY THIS PRODUCT</span><h2>필요한 성분만, 매일 간결하게</h2>
        <p>{{ product.description }}</p>
        <div class="story-grid"><div><b>01</b><strong>정교한 큐레이션</strong><p>고객의 관심 카테고리와 선택 이력을 추천에 반영합니다.</p></div><div><b>02</b><strong>신뢰할 수 있는 브랜드</strong><p>검증된 헬스케어 브랜드가 직접 등록한 제품입니다.</p></div><div><b>03</b><strong>지속 가능한 건강 관리</strong><p>매일 부담 없이 이어갈 수 있는 건강 구독을 제안합니다.</p></div></div>
      </section>
    </main>
    <div v-else-if="loading" class="loading-center"><div class="spinner"></div></div>
    <div v-else class="loading-center"><p class="empty-text">제품 정보를 불러오지 못했습니다.</p></div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import AppHeader from '@/components/AppHeader.vue'
import { useCourseStore } from '@/store/course.js'
import { enrollmentApi } from '@/api/enrollment.js'
import { useAuthStore } from '@/store/auth.js'

const route = useRoute(); const router = useRouter(); const courseStore = useCourseStore(); const auth = useAuthStore()
const enrolling = ref(false); const enrollError = ref(''); const enrollmentStatus = ref('NONE')
const product = computed(() => courseStore.selectedCourse)
const loading = computed(() => courseStore.loading)
const isAdmin = computed(() => auth.user?.role === 'INSTRUCTOR')
const displayEnrollmentCount = computed(() => Number(product.value?.enrollmentCount ?? product.value?.enrollment_count ?? 0).toLocaleString())
const displayPrice = computed(() => Number(product.value?.price ?? 0).toLocaleString())
const buttonLabel = computed(() => {
  if (isAdmin.value) return '관리자 계정은 구매할 수 없어요'
  if (enrollmentStatus.value === 'ACTIVE') return '나의 구독에서 확인하기'
  if (enrollmentStatus.value === 'PENDING') return '주문 처리 중'
  return '이 제품 구독 시작하기'
})
const buttonDisabled = computed(() => enrolling.value || isAdmin.value || enrollmentStatus.value === 'PENDING')
const helperText = computed(() => {
  if (isAdmin.value) return '관리자 계정에서는 제품 정보 확인만 가능합니다.'
  if (enrollmentStatus.value === 'ACTIVE') return '이미 나의 구독에 담긴 제품입니다.'
  if (enrollmentStatus.value === 'PENDING') return '주문이 접수되었습니다. 처리가 끝나면 나의 구독에 반영됩니다.'
  return '선택 완료 후 이 제품이 고객님의 추천 취향에 반영됩니다.'
})

async function loadEnrollmentStatus() {
  if (!auth.user?.id || !product.value?.id || isAdmin.value) return
  try {
    const res = await enrollmentApi.getMyEnrollments()
    const items = Array.isArray(res.data?.data) ? res.data.data : Array.isArray(res.data) ? res.data : []
    const matched = items.find(item => Number(item.courseId) === Number(product.value.id))
    enrollmentStatus.value = !matched ? 'NONE' : matched.status === 'ACTIVE' ? 'ACTIVE' : 'PENDING'
  } catch { enrollmentStatus.value = 'NONE' }
}

async function handlePrimaryAction() {
  enrollError.value = ''
  if (!product.value?.id) return
  if (enrollmentStatus.value === 'ACTIVE') return router.push('/enrollments')
  if (buttonDisabled.value) return
  enrolling.value = true
  try { await enrollmentApi.enroll(product.value.id); enrollmentStatus.value = 'PENDING'; setTimeout(() => router.push('/enrollments'), 1200) }
  catch (e) { enrollError.value = e.response?.data?.message || '주문 처리에 실패했습니다.' }
  finally { enrolling.value = false }
}

onMounted(async () => { await courseStore.fetchCourse(route.params.id); await loadEnrollmentStatus() })
watch(() => courseStore.selectedCourse, async value => { if (value?.id) await loadEnrollmentStatus() })
</script>

<style scoped>
.page-wrapper { min-height: 100vh; background: #fbfbf7; }
.detail-page { max-width: 1180px; margin: 0 auto; padding: 30px 24px 90px; }
.breadcrumb { display: flex; gap: 10px; font-size: 10px; color: #9aa29d; margin-bottom: 28px; }.breadcrumb em { font-style: normal; color: var(--color-primary); }
.product-detail { display: grid; grid-template-columns: 1.12fr .88fr; gap: 70px; align-items: start; }
.product-gallery { min-height: 590px; background: radial-gradient(circle at 70% 20%, #fff, transparent 32%), var(--soft); position: relative; overflow: hidden; display: grid; place-items: center; }
.product-gallery::before { content: ''; position: absolute; width: 430px; height: 430px; border: 1px solid color-mix(in srgb, var(--accent) 25%, transparent); border-radius: 50%; top: 30px; right: -130px; }
.gallery-code { position: absolute; top: 24px; left: 26px; font-size: 9px; letter-spacing: .18em; color: var(--accent); font-weight: 800; }
.gallery-note { position: absolute; bottom: 23px; left: 25px; font: 8px/1.7 Georgia, serif; letter-spacing: .16em; color: color-mix(in srgb, var(--accent) 70%, #555); }
.hero-bottle { width: 182px; height: 315px; border-radius: 22px 22px 32px 32px; background: linear-gradient(90deg, #4a2816, #a66d36 45%, #3c2113); position: relative; z-index: 2; box-shadow: 0 35px 50px rgba(65,39,22,.28); }
.hero-bottle > i { position: absolute; width: 126px; height: 40px; left: 28px; top: -29px; background: linear-gradient(#dfc683, #9e762d); border-radius: 5px 5px 2px 2px; box-shadow: 0 5px 0 #70511f; }
.hero-bottle > div { position: absolute; left: 13px; right: 13px; top: 74px; bottom: 40px; background: #f8f1e2; display: flex; flex-direction: column; text-align: center; align-items: center; padding: 28px 12px; }
.hero-bottle small { font: 10px Georgia, serif; letter-spacing: .19em; color: #6e786f; }.hero-bottle strong { font: 34px Georgia, serif; color: var(--accent); margin: 42px 0 12px; }.hero-bottle span { font-size: 8px; color: #7d8580; }
.gallery-shadow { position: absolute; bottom: 95px; width: 290px; height: 45px; border-radius: 50%; background: rgba(42,42,30,.18); filter: blur(14px); }
.product-info { padding-top: 15px; }.category-label { font-size: 10px; color: var(--color-primary); letter-spacing: .15em; font-weight: 800; }
.product-info h1 { font: 42px/1.24 Georgia, 'Noto Serif KR', serif; letter-spacing: -.04em; margin: 18px 0 13px; }.benefit { color: #727c76; font-size: 15px; line-height: 1.7; }
.ingredient-box { background: #eef2eb; padding: 17px 18px; display: flex; flex-direction: column; gap: 5px; margin: 28px 0 22px; }.ingredient-box span { font-size: 8px; letter-spacing: .18em; color: #849088; }.ingredient-box strong { font-size: 13px; color: var(--color-primary); }
.meta-row, .price-row { display: flex; justify-content: space-between; padding: 12px 0; border-bottom: 1px solid var(--color-border); font-size: 12px; }.meta-row span, .price-row span { color: #929994; }.meta-row strong { font-size: 12px; }.price-row { align-items: end; padding: 20px 0; }.price-row strong { font: 25px Georgia, serif; }
.buy-button { margin-top: 20px; width: 100%; padding: 17px; background: var(--color-primary); color: white; font-size: 14px; font-weight: 800; }.buy-button:hover:not(:disabled) { background: var(--color-primary-dark); }.buy-button:disabled { opacity: .55; cursor: default; }
.helper-text { text-align: center; color: #969d98; font-size: 10px; margin: 9px 0; }.error-msg { color: #b8423c; font-size: 11px; text-align: center; }.service-notes { display: flex; justify-content: space-between; gap: 8px; margin-top: 22px; color: #7f8983; font-size: 9px; }
.story-section { margin-top: 95px; padding-top: 70px; border-top: 1px solid var(--color-border); text-align: center; }.story-section > span { color: var(--color-primary); font-size: 9px; letter-spacing: .2em; font-weight: 800; }.story-section > h2 { font: 34px Georgia, 'Noto Serif KR', serif; margin: 12px 0; }.story-section > p { color: #7b847f; font-size: 13px; }
.story-grid { display: grid; grid-template-columns: repeat(3,1fr); gap: 16px; text-align: left; margin-top: 40px; }.story-grid div { background: #f0f2ec; padding: 28px; }.story-grid b { color: #a2aaa4; font: 12px Georgia, serif; }.story-grid strong { display: block; margin: 22px 0 8px; font: 17px Georgia, 'Noto Serif KR', serif; }.story-grid p { color: #7d8580; font-size: 11px; line-height: 1.6; }
.loading-center { min-height: 60vh; display: grid; place-items: center; }
/* MZ visual theme */
.product-gallery { border: 2px solid #171717; border-radius: 28px; }
.hero-bottle { background: #fff; border: 4px solid #171717; border-radius: 36px; box-shadow: 12px 14px 0 color-mix(in srgb, var(--accent) 65%, white); transform: rotate(3deg); }
.hero-bottle > i { background: #171717; box-shadow: none; border-radius: 12px 12px 4px 4px; }
.hero-bottle > div { background: var(--soft); border-radius: 22px; }
.ingredient-box { background: #dcff43; border: 2px solid #171717; border-radius: 16px; }
.buy-button { border-radius: 16px; color: #dcff43; box-shadow: 5px 5px 0 #6657ef; }
.story-grid div { border: 2px solid #171717; border-radius: 20px; }
.story-grid div:nth-child(1) { background: #ffe0de; }.story-grid div:nth-child(2) { background: #e1e5ff; }.story-grid div:nth-child(3) { background: #dcff43; }
@media (max-width: 850px) { .product-detail { grid-template-columns: 1fr; gap: 38px; }.product-gallery { min-height: 470px; }.story-grid { grid-template-columns: 1fr; } }
@media (max-width: 520px) { .detail-page { padding-inline: 16px; }.product-gallery { min-height: 410px; }.hero-bottle { transform: scale(.78); }.product-info h1 { font-size: 34px; }.service-notes { flex-direction: column; }.story-section { margin-top: 60px; } }
</style>

<template>
  <div class="page-wrapper"><AppHeader />
    <main class="routine-page">
      <div class="page-head"><span>나의 건강 관리</span><h1>나의 건강 구독</h1><p>내가 선택한 제품과 진행 상태를 한눈에 확인하세요.</p></div>
      <div v-if="loading" class="loading-center"><div class="spinner"></div></div>
      <div v-else-if="enrollments.length" class="routine-list fade-in">
        <article v-for="item in enrollments" :key="item.id" class="routine-card">
          <div class="mini-product" :style="{ '--accent': item.course.accent, '--soft': item.course.softColor }"><div class="mini-bottle"><i></i><b>{{ item.course.categoryCode }}</b></div></div>
          <div class="routine-info"><span>{{ item.course.category }} · {{ item.course.ingredient }}</span><h3>{{ item.course.title }}</h3><p>{{ item.course.benefit }}</p></div>
          <div class="routine-status"><span :class="item.status === 'ACTIVE' ? 'active' : 'pending'">{{ item.status === 'ACTIVE' ? '구독 진행 중' : '주문 처리 중' }}</span><router-link :to="`/courses/${item.courseId}`">제품 보기 →</router-link></div>
        </article>
      </div>
      <div v-else class="empty-state"><div>○</div><h2>아직 시작한 구독이 없어요</h2><p>나에게 맞는 건강 제품을 찾아 첫 번째 구독을 시작해보세요.</p><router-link to="/courses" class="btn btn-primary">제품 둘러보기</router-link></div>
    </main>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import AppHeader from '@/components/AppHeader.vue'
import { enrollmentApi } from '@/api/enrollment.js'
import { useAuthStore } from '@/store/auth.js'
import { enhanceProduct } from '@/utils/productCatalog.js'
const router = useRouter(); const auth = useAuthStore(); const enrollments = ref([]); const loading = ref(true)
const isPartner = computed(() => auth.user?.role === 'INSTRUCTOR')
onMounted(async () => {
  if (isPartner.value) return router.replace('/me')
  try {
    const res = await enrollmentApi.getMyEnrollments(); const list = Array.isArray(res.data?.data) ? res.data.data : Array.isArray(res.data) ? res.data : []
    enrollments.value = list.map(item => ({ ...item, course: enhanceProduct(item.course || { id: item.courseId, category: 'OTHER', title: '건강 구독 제품' }) }))
  } catch { enrollments.value = [] } finally { loading.value = false }
})
</script>

<style scoped>
.page-wrapper { min-height: 100vh; background: #f8f8f3; }.routine-page { max-width: 1040px; margin: 0 auto; padding: 65px 24px 100px; }.page-head { margin-bottom: 38px; }.page-head > span { color: var(--color-primary); font-size: 11px; letter-spacing: -.02em; font-weight: 700; }.page-head h1 { font-size: 36px; font-weight: 700; letter-spacing: -.05em; margin: 8px 0; }.page-head p { color: #7d8681; font-size: 13px; }
.routine-list { display: flex; flex-direction: column; gap: 12px; }.routine-card { display: grid; grid-template-columns: 150px 1fr 130px; gap: 24px; align-items: center; background: #fff; border: 1px solid var(--color-border); padding: 15px; }.mini-product { height: 130px; background: var(--soft); display: grid; place-items: end center; overflow: hidden; }.mini-bottle { width: 53px; height: 83px; border-radius: 7px 7px 10px 10px; background: #75502d; position: relative; display: grid; place-items: center; box-shadow: 0 9px 18px rgba(50,35,20,.2); }.mini-bottle i { position: absolute; top: -9px; width: 37px; height: 12px; background: #c7a452; }.mini-bottle b { background: #f7f0e2; color: var(--accent); width: 43px; text-align: center; padding: 15px 2px; font: 10px Georgia,serif; }.routine-info > span { color: var(--color-primary); font-size: 9px; font-weight: 700; }.routine-info h3 { font: 19px Georgia, 'Noto Serif KR', serif; margin: 6px 0; }.routine-info p { color: #858d88; font-size: 11px; }.routine-status { text-align: right; display: flex; flex-direction: column; align-items: end; gap: 18px; }.routine-status > span { font-size: 9px; padding: 5px 9px; }.routine-status .active { color: #37654d; background: #e8f2eb; }.routine-status .pending { color: #8a672d; background: #f8efd9; }.routine-status a { color: var(--color-primary); font-size: 10px; font-weight: 700; }
.empty-state { padding: 100px 20px; text-align: center; background: white; border: 2px solid #171717; border-radius: 24px; }.empty-state div { font-size: 38px; color: #6657ef; }.empty-state h2 { font: 24px Georgia, 'Noto Serif KR', serif; margin: 12px; }.empty-state p { color: #879089; font-size: 12px; margin-bottom: 22px; }.loading-center { min-height: 400px; display: grid; place-items: center; }
.routine-card { border: 2px solid #171717; border-radius: 22px; }.routine-card:hover { transform: translateY(-3px); box-shadow: 5px 5px 0 #171717; }
.mini-product { border-radius: 16px; }.mini-bottle { background: #fff; border: 2px solid #171717; border-radius: 14px; box-shadow: 5px 6px 0 var(--accent); }.mini-bottle i { background: #171717; border-radius: 5px 5px 2px 2px; }.mini-bottle b { background: var(--soft); }
@media (max-width: 650px) { .routine-card { grid-template-columns: 95px 1fr; }.mini-product { height: 105px; }.routine-status { grid-column: 1 / -1; flex-direction: row; align-items: center; justify-content: space-between; }.routine-page { padding: 42px 16px; } }
</style>

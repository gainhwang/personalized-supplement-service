<template>
  <div class="page-wrapper">
    <AppHeader />
    <div class="page-layout">
      <aside class="sidebar">
        <div class="sidebar-section">
          <div class="sidebar-label">메뉴</div>

          <router-link to="/courses" class="sidebar-item">
            <span class="si-icon">✦</span> 전체 제품
          </router-link>

          <router-link
            v-if="!isInstructor"
            to="/enrollments"
            class="sidebar-item"
          >
            <span class="si-icon">○</span> 나의 구독
          </router-link>

          <router-link to="/me" class="sidebar-item active">
            <span class="si-icon">◇</span> {{ isInstructor ? '관리자 센터' : '맞춤 추천' }}
          </router-link>
        </div>

        <div class="sidebar-section">
          <div class="sidebar-label">계정</div>
          <button class="sidebar-item sidebar-btn" @click="handleLogout">
            <span class="si-icon">🚪</span> 로그아웃
          </button>
        </div>
      </aside>

      <main class="main-content">
        <!-- 프로필 카드 -->
        <div class="profile-card fade-in-up">
          <div class="profile-avatar">{{ auth.user?.name?.charAt(0) || '?' }}</div>
          <div class="profile-info">
            <h2 class="profile-name">{{ auth.user?.name || '사용자' }}</h2>
            <p class="profile-email">{{ auth.user?.email || '-' }}</p>
            <span class="badge" :class="isInstructor ? 'badge-amber' : 'badge-blue'">
              {{ isInstructor ? '관리자' : '웰니스 멤버' }}
            </span>
          </div>
          <div v-if="isInstructor && savedProfile?.company" class="profile-company"><span>ADMIN</span><strong>{{ savedProfile.company }}</strong><small>{{ savedProfile.businessType }} · {{ savedProfile.department || '관리자 계정' }}</small></div>
        </div>

        <!-- 학생 화면 -->
        <section v-if="!isInstructor" class="recommend-section">
          <div v-if="savedProfile && hasPurchaseHistory" class="wellness-signal">
            <div class="signal-score"><strong>{{ profileMatchScore }}</strong><span>프로필<br>적합도</span></div>
            <div class="signal-content"><span>나의 추천 기준</span><h3>{{ profileHeadline }}</h3><div class="signal-tags"><i v-for="label in profileConcernLabels" :key="label">{{ label }}</i><i v-for="label in profileLifestyleLabels.slice(0, 2)" :key="label" class="lifestyle">{{ label }}</i></div></div>
          </div>
          <div class="section-head"><div><span class="section-kicker">맞춤 추천</span><h3 class="section-title">{{ auth.user?.name || '고객' }}님을 위해 골랐어요</h3></div><span v-if="hasPurchaseHistory" class="section-subtitle">최근 구매 이력을 반영했어요.</span></div>

          <p v-if="recommendMessage" class="recommend-message">
            {{ recommendMessage }}
          </p>

          <div v-if="recommendLoading" class="loading-row">
            <div v-for="i in 3" :key="i" class="skeleton-card">
              <div class="skeleton-thumb"></div>
              <div class="skeleton-body">
                <div class="skeleton-line short"></div>
                <div class="skeleton-line"></div>
              </div>
            </div>
          </div>

          <div v-else-if="recommendations.length" class="recommend-grid fade-in">
            <CourseCard v-for="c in recommendations" :key="c.id" :course="c" show-match />
          </div>

          <p v-else-if="recommendError" class="empty-text">
            {{ recommendError }}
          </p>

          <p v-else class="empty-text">
            아직 추천할 제품이 없습니다.
          </p>
        </section>

        <!-- 강사 화면 -->
        <section v-else class="instructor-section">
          <div class="section-head">
            <div><span class="section-kicker">ADMIN INSIGHT</span><h3 class="section-title">등록 제품 현황</h3></div>
            <span class="section-subtitle">등록 제품과 고객 선택 현황을 확인할 수 있습니다.</span>
          </div>

          <div class="summary-cards">
            <div class="summary-card">
              <div class="summary-label">등록 제품 수</div>
              <div class="summary-value">{{ myCourses.length }}</div>
            </div>
            <div class="summary-card">
              <div class="summary-label">누적 고객 선택</div>
              <div class="summary-value">{{ totalEnrollmentCount }}</div>
            </div>
          </div>

          <div v-if="instructorLoading" class="loading-row instructor-loading">
            <div v-for="i in 3" :key="i" class="skeleton-card">
              <div class="skeleton-thumb"></div>
              <div class="skeleton-body">
                <div class="skeleton-line short"></div>
                <div class="skeleton-line"></div>
              </div>
            </div>
          </div>

          <div v-else-if="myCourses.length" class="instructor-course-list fade-in">
            <div
              v-for="course in myCourses"
              :key="course.id"
              class="instructor-course-card"
            >
              <div class="course-card-top">
                <div>
                  <h4 class="course-title">{{ course.title }}</h4>
                  <p class="course-desc">{{ course.description || '설명이 없습니다.' }}</p>
                </div>
                <span
                  class="status-badge"
                  :class="course.status === 'ACTIVE' ? 'status-active' : 'status-inactive'"
                >
                  {{ course.status || 'UNKNOWN' }}
                </span>
              </div>

              <div class="course-meta-grid">
                <div class="meta-box">
                  <div class="meta-label">카테고리</div>
                  <div class="meta-value">{{ course.category || '-' }}</div>
                </div>
                <div class="meta-box">
                  <div class="meta-label">구독료</div>
                  <div class="meta-value">{{ formatPrice(course.price) }}</div>
                </div>
                <div class="meta-box">
                  <div class="meta-label">고객 선택</div>
                  <div class="meta-value">
                    {{ course.enrollment_count ?? course.enrollmentCount ?? 0 }}명
                  </div>
                </div>
                <div class="meta-box">
                  <div class="meta-label">제품 ID</div>
                  <div class="meta-value">#{{ course.id }}</div>
                </div>
              </div>

              <div class="course-card-actions">
                <router-link :to="`/courses/${course.id}`" class="action-btn action-secondary">
                  제품 보기
                </router-link>
                <button class="action-btn action-edit" @click="openEdit(course)">수정</button>
                <button class="action-btn action-delete" @click="handleDelete(course)">삭제</button>
              </div>
            </div>
          </div>

          <p v-else-if="instructorError" class="empty-text">
            {{ instructorError }}
          </p>

          <p v-else class="empty-text">
            아직 등록한 제품이 없습니다.
          </p>

          <!-- 수정 모달 -->
          <div v-if="editTarget" class="edit-overlay" @click.self="editTarget = null">
            <div class="edit-modal">
              <h3>제품 수정</h3>
              <form class="edit-form" @submit.prevent="handleUpdate">
                <label>제품명<input v-model.trim="editForm.title" required></label>
                <label>설명<textarea v-model.trim="editForm.description" rows="4"></textarea></label>
                <div class="edit-row">
                  <label>카테고리
                    <select v-model="editForm.category">
                      <option value="BACKEND">눈 건강</option>
                      <option value="FRONTEND">간 건강</option>
                      <option value="DEVOPS">뼈·관절</option>
                      <option value="DATA_SCIENCE">활력·체력</option>
                      <option value="MOBILE">데일리 케어</option>
                      <option value="SECURITY">면역 건강</option>
                      <option value="DATABASE">장 건강</option>
                      <option value="OTHER">맞춤 케어</option>
                    </select>
                  </label>
                  <label>월 구독료<input v-model.number="editForm.price" type="number" min="0" step="1000"></label>
                </div>
                <p v-if="editError" class="edit-error">{{ editError }}</p>
                <div class="edit-actions">
                  <button type="button" class="action-btn action-secondary" @click="editTarget = null">취소</button>
                  <button type="submit" class="action-btn action-primary" :disabled="editLoading">{{ editLoading ? '저장 중...' : '저장' }}</button>
                </div>
              </form>
            </div>
          </div>
        </section>
      </main>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import AppHeader from '@/components/AppHeader.vue'
import CourseCard from '@/components/CourseCard.vue'
import { useAuthStore } from '@/store/auth.js'
import { enrollmentApi } from '@/api/enrollment.js'
import { courseApi } from '@/api/course.js'
import { enhanceProduct, displayRecommendationMessage } from '@/utils/productCatalog.js'
import { getWellnessProfile, getConcernLabel, getLifestyleLabel } from '@/utils/wellnessProfile.js'

const router = useRouter()
const auth = useAuthStore()

const isInstructor = computed(() => auth.user?.role === 'INSTRUCTOR')
const savedProfile = ref(getWellnessProfile(auth.user?.email))
const profileConcernLabels = computed(() => (savedProfile.value?.concerns || []).map(getConcernLabel))
const profileLifestyleLabels = computed(() => (savedProfile.value?.lifestyles || []).map(getLifestyleLabel))
const profileHeadline = computed(() => profileConcernLabels.value.length ? `${profileConcernLabels.value.slice(0, 2).join(' · ')} 케어가 필요해요` : '나의 구매 데이터를 분석하고 있어요')
const profileMatchScore = computed(() => Math.min(98, 72 + profileConcernLabels.value.length * 6 + profileLifestyleLabels.value.length * 2))

/* 학생용 */
const recommendations = ref([])
const recommendLoading = ref(true)
const recommendError = ref('')
const recommendMessage = ref('')
const hasPurchaseHistory = ref(false)

/* 강사용 */
const myCourses = ref([])
const instructorLoading = ref(true)
const instructorError = ref('')

/* 수정/삭제 */
const editTarget = ref(null)
const editForm = ref({ title: '', description: '', category: '', price: 0 })
const editLoading = ref(false)
const editError = ref('')

function openEdit(course) {
  editTarget.value = course
  editForm.value = {
    title: course.title || '',
    description: course.description || '',
    category: course.rawCategory || course.category || '',
    price: Number(course.price || 0)
  }
  editError.value = ''
}

async function handleUpdate() {
  editLoading.value = true
  editError.value = ''
  try {
    await courseApi.update(editTarget.value.id, editForm.value)
    editTarget.value = null
    await loadInstructorCourses()
  } catch (e) {
    editError.value = e.response?.data?.message || '수정에 실패했습니다.'
  } finally {
    editLoading.value = false
  }
}

async function handleDelete(course) {
  if (!confirm(`"${course.title}" 제품을 삭제하시겠습니까?`)) return
  try {
    await courseApi.remove(course.id)
    await loadInstructorCourses()
  } catch (e) {
    alert(e.response?.data?.message || '삭제에 실패했습니다.')
  }
}

const totalEnrollmentCount = computed(() =>
  myCourses.value.reduce((sum, course) => {
    const count = Number(course.enrollment_count ?? course.enrollmentCount ?? 0)
    return sum + (Number.isNaN(count) ? 0 : count)
  }, 0)
)

function handleLogout() {
  auth.logout()
  router.push('/')
}

function formatPrice(price) {
  const value = Number(price ?? 0)
  if (Number.isNaN(value)) return '-'
  return `${value.toLocaleString()}원/월`
}

/**
 * course 객체에서 강사 식별자 추출
 */
function getCourseInstructorId(course) {
  return (
    course.instructorId ??
    course.instructor_id ??
    course.instructor ??
    course.teacherId ??
    course.teacher_id ??
    null
  )
}

async function loadStudentRecommendations() {
  try {
    if (!auth.user) {
      console.warn('[MyPage] auth.user is missing')
      recommendError.value = '맞춤 제품을 준비 중입니다.'
      return
    }

    if (!auth.user.id) {
      console.warn('[MyPage] auth.user.id is missing:', auth.user)
      recommendError.value = '맞춤 제품을 준비 중입니다.'
      return
    }

    const res = await enrollmentApi.getRecommendations(auth.user.id)
    console.log('[MyPage] recommendation response:', res.data)

    const payload = res.data
    hasPurchaseHistory.value = !!payload?.basedOnCategory

    if (Array.isArray(payload?.recommendedCourses)) {
      recommendations.value = payload.recommendedCourses.map(enhanceProduct)
      recommendMessage.value = displayRecommendationMessage(payload.message, recommendations.value)
    } else if (Array.isArray(payload?.data)) {
      recommendations.value = payload.data.map(enhanceProduct)
      recommendMessage.value = displayRecommendationMessage(payload.message, recommendations.value)
    } else if (Array.isArray(payload)) {
      recommendations.value = payload.map(enhanceProduct)
      recommendMessage.value = displayRecommendationMessage('', recommendations.value)
    } else {
      console.warn('[MyPage] unexpected recommendation response shape:', payload)
      recommendations.value = []
      recommendMessage.value = ''
    }
  } catch (error) {
    console.error('[MyPage] failed to load recommendations:', error)
    recommendError.value = '현재 맞춤 제품을 불러오지 못했습니다. 잠시 후 다시 시도해 주세요.'
  } finally {
    recommendLoading.value = false
  }
}

async function loadInstructorCourses() {
  try {
    if (!auth.user) {
      console.warn('[MyPage] instructor auth.user is missing')
      instructorError.value = '제품 정보를 불러오지 못했습니다.'
      return
    }

    if (!auth.user.id) {
      console.warn('[MyPage] instructor auth.user.id is missing:', auth.user)
      instructorError.value = '제품 정보를 불러오지 못했습니다.'
      return
    }

    const res = await courseApi.getAll()
    console.log('[MyPage] course list response:', res.data)

    let courses = []

    if (Array.isArray(res.data?.data)) {
      courses = res.data.data
    } else if (Array.isArray(res.data)) {
      courses = res.data
    } else {
      console.warn('[MyPage] unexpected course response shape:', res.data)
    }

    console.log('[MyPage] auth.user =', auth.user)
    console.log('[MyPage] courses =', courses)
    console.log('[MyPage] first course =', courses[0])

    courses.forEach(course => {
      console.log('[MyPage] instructor fields check:', {
        courseId: course.id,
        instructorId: course.instructorId,
        instructor_id: course.instructor_id,
        instructor: course.instructor,
        teacherId: course.teacherId,
        teacher_id: course.teacher_id,
        rawCourse: course
      })
    })

    const instructorId = Number(auth.user.id)

    myCourses.value = courses.filter(course => {
      const courseInstructorId = Number(getCourseInstructorId(course))
      return !Number.isNaN(courseInstructorId) && courseInstructorId === instructorId
    }).map(enhanceProduct)

    console.log('[MyPage] filtered myCourses =', myCourses.value)
  } catch (error) {
    console.error('[MyPage] failed to load instructor courses:', error)
    instructorError.value = '현재 제품 정보를 불러오지 못했습니다. 잠시 후 다시 시도해 주세요.'
  } finally {
    instructorLoading.value = false
  }
}

onMounted(async () => {
  savedProfile.value = getWellnessProfile(auth.user?.email)
  if (isInstructor.value) {
    recommendLoading.value = false
    await loadInstructorCourses()
  } else {
    instructorLoading.value = false
    await loadStudentRecommendations()
  }
})
</script>

<style scoped>
.page-wrapper {
  min-height: 100vh;
  background: var(--color-bg-secondary);
}

.page-layout {
  max-width: 1200px;
  margin: 0 auto;
  padding: 32px 24px;
  display: grid;
  grid-template-columns: 220px 1fr;
  gap: 28px;
}

.sidebar {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.sidebar-section {
  display: flex;
  flex-direction: column;
  gap: 2px;
  margin-bottom: 8px;
}

.sidebar-label {
  font-size: 10px;
  font-weight: 600;
  text-transform: uppercase;
  letter-spacing: 0.08em;
  color: var(--color-text-muted);
  padding: 8px 12px 4px;
}

.sidebar-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 9px 12px;
  border-radius: var(--radius-md);
  font-size: 14px;
  color: var(--color-text-secondary);
  transition: var(--transition);
  background: none;
  border: none;
  width: 100%;
  text-align: left;
  cursor: pointer;
  font-family: var(--font-sans);
  text-decoration: none;
}

.sidebar-item:hover {
  background: var(--color-bg-tertiary);
  color: var(--color-text-primary);
}

.sidebar-item.active {
  background: var(--color-primary-light);
  color: var(--color-primary);
  font-weight: 500;
}

.si-icon {
  font-size: 15px;
}

.main-content {
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 32px;
}

.profile-card {
  display: flex;
  align-items: center;
  gap: 20px;
  background: var(--color-bg-primary);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-lg);
  padding: 28px;
  box-shadow: var(--shadow-sm);
}
.section-kicker { display: block; color: var(--color-primary); font-size: 11px; font-weight: 700; letter-spacing: -.02em; margin-bottom: 5px; }

.profile-avatar {
  width: 64px;
  height: 64px;
  border-radius: 50%;
  background: var(--color-primary-light);
  color: var(--color-primary);
  font-size: 24px;
  font-weight: 700;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.profile-info {
  display: flex;
  flex-direction: column;
  gap: 4px;
}
.profile-company { margin-left: auto; padding-left: 25px; border-left: 1px solid var(--color-border); display: flex; flex-direction: column; align-items: flex-end; }
.profile-company span { color: var(--color-primary); font-size: 8px; letter-spacing: .16em; font-weight: 800; }
.profile-company strong { font: 17px Georgia, 'Noto Serif KR', serif; margin: 4px 0; }
.profile-company small { color: var(--color-text-muted); font-size: 9px; }
.wellness-signal { background: #6657ef; color: #fff; border: 2px solid #171717; border-radius: 22px; box-shadow: 7px 7px 0 #171717; padding: 24px 28px; display: grid; grid-template-columns: 82px 1fr auto; gap: 24px; align-items: center; margin-bottom: 30px; }
.signal-score { width: 74px; height: 74px; border: 1px solid #668272; border-radius: 50%; display: flex; align-items: center; justify-content: center; flex-direction: column; }
.signal-score strong { font: 26px Georgia, serif; color: #dcff43; line-height: 1; }.signal-score span { font-size: 7px; letter-spacing: -.01em; color: #dcd7ff; text-align: center; margin-top: 4px; }
.signal-content > span { color: #9bb0a4; font-size: 7px; letter-spacing: .18em; }.signal-content h3 { font: 18px Georgia, 'Noto Serif KR', serif; margin: 4px 0 9px; }
.signal-tags { display: flex; flex-wrap: wrap; gap: 5px; }.signal-tags i { font-style: normal; font-size: 8px; background: #dcff43; color: #171717; padding: 5px 8px; border-radius: 999px; }.signal-tags i.lifestyle { background: #ff7770; color: #171717; }
.signal-caption { color: #9eb0a5; font-size: 8px; line-height: 1.7; text-align: right; }

.profile-name {
  font-size: 20px;
  font-weight: 700;
}

.profile-email {
  font-size: 14px;
  color: var(--color-text-secondary);
}

.badge {
  display: inline-flex;
  align-items: center;
  width: fit-content;
  padding: 6px 12px;
  border-radius: 999px;
  font-size: 12px;
  font-weight: 600;
}

.badge-blue {
  background: #e8f1ff;
  color: #2563eb;
}

.badge-amber {
  background: #f7edd8;
  color: #9a6700;
}

.section-head {
  display: flex;
  flex-direction: column;
  gap: 6px;
  margin-bottom: 12px;
}

.section-title {
  font-size: 18px;
  font-weight: 700;
}

.section-subtitle {
  font-size: 13px;
  color: var(--color-text-muted);
}

.recommend-message {
  margin-bottom: 14px;
  font-size: 13px;
  color: var(--color-text-secondary);
}

.recommend-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
}

.loading-row {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
}

.instructor-loading {
  margin-bottom: 20px;
}

.skeleton-card {
  background: var(--color-bg-primary);
  border-radius: var(--radius-lg);
  overflow: hidden;
  border: 1px solid var(--color-border);
}

.skeleton-thumb {
  height: 110px;
  background: linear-gradient(90deg, #f0f0f0 25%, #e0e0e0 50%, #f0f0f0 75%);
  background-size: 200% 100%;
  animation: shimmer 1.4s infinite;
}

.skeleton-body {
  padding: 14px 16px;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.skeleton-line {
  height: 12px;
  border-radius: 6px;
  background: linear-gradient(90deg, #f0f0f0 25%, #e0e0e0 50%, #f0f0f0 75%);
  background-size: 200% 100%;
  animation: shimmer 1.4s infinite;
}

.skeleton-line.short {
  width: 40%;
}

.summary-cards {
  display: grid;
  grid-template-columns: repeat(2, minmax(160px, 220px));
  gap: 16px;
  margin-bottom: 20px;
}

.summary-card {
  background: var(--color-bg-primary);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-lg);
  padding: 18px 20px;
  box-shadow: var(--shadow-sm);
}

.summary-label {
  font-size: 12px;
  color: var(--color-text-muted);
  margin-bottom: 8px;
}

.summary-value {
  font-size: 28px;
  font-weight: 700;
  color: var(--color-text-primary);
}

.instructor-course-list {
  display: grid;
  gap: 18px;
}

.instructor-course-card {
  background: var(--color-bg-primary);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-lg);
  padding: 22px;
  box-shadow: var(--shadow-sm);
}

.course-card-top {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 18px;
}

.course-title {
  font-size: 18px;
  font-weight: 700;
  margin-bottom: 8px;
}

.course-desc {
  font-size: 14px;
  color: var(--color-text-secondary);
  line-height: 1.5;
  white-space: pre-line;
}

.status-badge {
  display: inline-flex;
  align-items: center;
  white-space: nowrap;
  border-radius: 999px;
  padding: 6px 10px;
  font-size: 12px;
  font-weight: 600;
}

.status-active {
  background: #eaf8ef;
  color: #0f8a3b;
}

.status-inactive {
  background: #f3f4f6;
  color: #6b7280;
}

.course-meta-grid {
  display: grid;
  grid-template-columns: repeat(4, 1fr);
  gap: 12px;
  margin-bottom: 18px;
}

.meta-box {
  background: var(--color-bg-secondary);
  border-radius: var(--radius-md);
  padding: 14px;
}

.meta-label {
  font-size: 12px;
  color: var(--color-text-muted);
  margin-bottom: 6px;
}

.meta-value {
  font-size: 15px;
  font-weight: 600;
  color: var(--color-text-primary);
}

.course-card-actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
}

.action-btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  text-decoration: none;
  border-radius: var(--radius-md);
  padding: 10px 16px;
  font-size: 14px;
  font-weight: 600;
  transition: var(--transition);
}

.action-primary {
  background: var(--color-primary);
  color: white;
}

.action-primary:hover {
  opacity: 0.92;
}

.action-secondary {
  background: var(--color-bg-secondary);
  color: var(--color-text-primary);
  border: 1px solid var(--color-border);
}

.action-edit {
  background: #e1e5ff;
  color: #5267ff;
  border: none;
  cursor: pointer;
}

.action-delete {
  background: #ffe1df;
  color: #d93025;
  border: none;
  cursor: pointer;
}

.edit-overlay {
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.4);
  display: grid;
  place-items: center;
  z-index: 100;
}

.edit-modal {
  background: #fff;
  border-radius: 16px;
  padding: 28px;
  width: 90%;
  max-width: 500px;
  box-shadow: 0 20px 60px rgba(0,0,0,0.2);
}

.edit-modal h3 {
  font-size: 18px;
  font-weight: 700;
  margin-bottom: 16px;
}

.edit-form {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.edit-form label {
  display: flex;
  flex-direction: column;
  gap: 4px;
  font-size: 12px;
  font-weight: 600;
  color: var(--color-text-secondary);
}

.edit-form input,
.edit-form textarea,
.edit-form select {
  padding: 10px 12px;
  border: 1px solid var(--color-border);
  border-radius: 8px;
  font-size: 14px;
  font-family: inherit;
  outline: none;
}

.edit-form input:focus,
.edit-form textarea:focus,
.edit-form select:focus {
  border-color: var(--color-primary);
}

.edit-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 12px;
}

.edit-error {
  color: #d93025;
  font-size: 12px;
  background: #fef2f2;
  padding: 8px 12px;
  border-radius: 8px;
}

.edit-actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
  margin-top: 4px;
}

.empty-text {
  color: var(--color-text-muted);
  font-size: 14px;
}

@keyframes shimmer {
  to {
    background-position: -200% 0;
  }
}

@media (max-width: 992px) {
  .page-layout {
    grid-template-columns: 1fr;
  }

  .recommend-grid,
  .loading-row,
  .course-meta-grid {
    grid-template-columns: 1fr;
  }

  .summary-cards {
    grid-template-columns: 1fr 1fr;
  }
}

@media (max-width: 650px) {
  .wellness-signal { grid-template-columns: 70px 1fr; padding: 20px; gap: 15px; }
  .signal-caption { display: none; }
  .profile-company { display: none; }
}

@media (max-width: 640px) {
  .profile-card {
    flex-direction: column;
    align-items: flex-start;
  }

  .course-card-top {
    flex-direction: column;
  }

  .summary-cards {
    grid-template-columns: 1fr;
  }
}
</style>

<template>
  <div class="landing">
    <AppHeader />

    <main>
      <section class="hero">
        <img :src="heroImage" alt="개인 맞춤 건강기능식품" class="hero-bg" />
        <div class="hero-shade"></div>
        <div class="hero-inner">
          <div class="hero-content fade-in-up">
            <span class="eyebrow"><i></i> 나를 이해하는 건강 추천</span>
            <h1>매일의 건강에,<br><em>나만의 답</em>을 찾다</h1>
            <p>관심 건강 영역과 선택 이력을 바탕으로<br>지금 나에게 필요한 제품을 섬세하게 추천해요.</p>
            <div class="hero-actions">
              <router-link :to="auth.isAuthenticated ? '/me' : '/login'" class="btn btn-primary btn-lg">내 맞춤 추천 보기</router-link>
              <router-link :to="auth.isAuthenticated ? '/courses' : '/login'" class="text-link">제품 둘러보기 <span>↗</span></router-link>
            </div>
            <div class="trust-row">
              <span><b>01</b> 취향 데이터 분석</span>
              <span><b>02</b> 건강 카테고리 매칭</span>
              <span><b>03</b> 개인화 큐레이션</span>
            </div>
          </div>
        </div>
      </section>

      <section class="category-section">
        <div class="category-ticker" aria-hidden="true">
          <div>
            <span>눈이 뻑뻑한 날</span><b>✦</b>
            <span>약속이 많았던 주</span><b>✦</b>
            <span>운동을 시작한 오늘</span><b>✦</b>
            <span>기운이 필요한 아침</span><b>✦</b>
          </div>
        </div>

        <div class="category-inner">
          <div class="category-heading">
            <div>
              <div class="section-kicker">고민별로 바로 찾기</div>
              <h2>지금, 어디가 제일 신경 쓰여?</h2>
              <p>오늘 내 컨디션과 가장 가까운 카드를 골라보세요.</p>
            </div>
            <router-link :to="auth.isAuthenticated ? '/courses' : '/login'" class="all-products">
              전체 제품 <b>↗</b>
            </router-link>
          </div>

          <div class="concern-grid">
            <router-link
              v-for="item in concerns"
              :key="item.title"
              :to="auth.isAuthenticated ? `/courses?category=${item.categoryLabel}` : '/login'"
              class="concern-card"
              :class="{ dark: item.dark }"
              :style="{ '--card': item.color, '--accent': item.accent }"
            >
              <div class="card-meta">
                <span>0{{ item.id }}</span>
                <em>{{ item.tag }}</em>
              </div>
              <img :src="item.icon" :alt="`${item.title} 아이콘`" class="concern-icon" />
              <div class="card-copy">
                <small>{{ item.situation }}</small>
                <h3>{{ item.title }}</h3>
                <p>{{ item.copy }}</p>
              </div>
              <div class="ingredient-list">
                <span v-for="ingredient in item.ingredients" :key="ingredient">{{ ingredient }}</span>
              </div>
              <div class="card-action"><span>제품 보기</span><b>↗</b></div>
            </router-link>
          </div>
        </div>
      </section>
    </main>
  </div>
</template>

<script setup>
import AppHeader from '@/components/AppHeader.vue'
import { useAuthStore } from '@/store/auth.js'
import heroImage from '@/assets/images/wellness-hero-mz.png'
import eyeIcon from '@/assets/images/health-icons/eye.png'
import liverIcon from '@/assets/images/health-icons/liver.png'
import jointIcon from '@/assets/images/health-icons/joint.png'
import energyIcon from '@/assets/images/health-icons/energy.png'

const auth = useAuthStore()
const concerns = [
  { id: 1, title: '눈 건강', situation: '스크린 타임이 길다면', copy: '하루 종일 바빴던 눈을 위한 포뮬러', ingredients: ['루테인', '비타민A'], icon: eyeIcon, tag: 'EYE CARE', categoryLabel: '눈 건강', color: '#ff6b67', accent: '#ffd6d3' },
  { id: 2, title: '간 건강', situation: '약속이 잦은 요즘', copy: '다음 날까지 가볍게 이어지는 컨디션', ingredients: ['밀크씨슬', '오메가3'], icon: liverIcon, tag: 'DAILY RESET', categoryLabel: '간 건강', color: '#4057f5', accent: '#cad1ff', dark: true },
  { id: 3, title: '뼈 · 관절', situation: '움직임을 오래 즐기고 싶다면', copy: '운동하는 날도 쉬는 날도 탄탄하게', ingredients: ['칼슘', '마그네슘'], icon: jointIcon, tag: 'MOVE MORE', categoryLabel: '뼈·관절', color: '#caff43', accent: '#efffc6' },
  { id: 4, title: '활력 · 체력', situation: '기운이 조금 부족한 날', copy: '지치기 전에 미리 채우는 데일리 에너지', ingredients: ['종합비타민', '프로폴리스'], icon: energyIcon, tag: 'ENERGY UP', categoryLabel: '활력·체력', color: '#b9a6ff', accent: '#e6dfff' }
]
</script>

<style scoped>
.landing { background: #fafaff; }
.hero { position: relative; min-height: 680px; overflow: hidden; background: #ddff31; border-bottom: 3px solid #171717; }
.hero-bg { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; }
.hero-shade { position: absolute; inset: 0; background: linear-gradient(90deg, rgba(222,255,55,.96) 0%, rgba(222,255,55,.82) 36%, rgba(222,255,55,.05) 55%, transparent 100%); }
.hero-inner { position: relative; max-width: 1200px; margin: 0 auto; min-height: 680px; padding: 94px 24px 60px; display: flex; align-items: center; }
.hero-content { max-width: 590px; }
.eyebrow, .section-kicker { color: var(--color-primary); font-size: 12px; letter-spacing: -.02em; font-weight: 700; }
.eyebrow { display: flex; align-items: center; gap: 9px; margin-bottom: 20px; }
.eyebrow i { width: 25px; height: 1px; background: var(--color-primary); }
.hero h1 { font-size: clamp(44px, 5.2vw, 68px); line-height: 1.16; letter-spacing: -.06em; font-weight: 750; margin-bottom: 22px; }
.hero h1 em { color: #4f43d9; font-style: normal; }
.hero-content > p { color: #34343a; font-size: 17px; line-height: 1.75; font-weight: 500; }
.hero-actions { display: flex; gap: 22px; align-items: center; margin-top: 34px; }
.btn-lg { padding: 15px 25px; border-radius: 999px; box-shadow: 5px 5px 0 #6653ff; }
.text-link { font-size: 14px; font-weight: 800; color: var(--color-primary); border-bottom: 2px solid #171717; padding: 8px 0; }
.text-link span { margin-left: 7px; }
.trust-row { display: flex; margin-top: 72px; gap: 0; color: #748078; font-size: 11px; letter-spacing: .02em; }
.trust-row span { padding: 0 18px; border-left: 1px solid #c8cdc5; }
.trust-row span:first-child { padding-left: 0; border: 0; }
.trust-row b { color: var(--color-primary); margin-right: 6px; }
.category-section { overflow: hidden; background: #f7f7fb; }
.category-ticker { overflow: hidden; background: #171717; color: #fff; border-bottom: 2px solid #171717; }
.category-ticker > div { min-width: max-content; padding: 13px 24px; display: flex; justify-content: center; align-items: center; gap: 30px; font-size: 12px; font-weight: 750; letter-spacing: -.01em; }
.category-ticker b { color: #dcff43; font-size: 15px; }
.category-inner { max-width: 1200px; margin: 0 auto; padding: 82px 24px 90px; }
.category-heading { display: flex; justify-content: space-between; align-items: end; margin-bottom: 32px; }
.category-heading h2 { margin-top: 10px; font-size: clamp(32px, 3.4vw, 44px); line-height: 1.15; letter-spacing: -.055em; font-weight: 800; }
.category-heading p { margin-top: 11px; color: #707078; font-size: 14px; }
.all-products { display: flex; align-items: center; gap: 12px; padding: 7px 7px 7px 16px; border: 2px solid #171717; border-radius: 999px; color: #171717; font-size: 12px; font-weight: 800; background: #fff; transition: .2s ease; }
.all-products b { width: 31px; height: 31px; display: grid; place-items: center; border-radius: 50%; background: #171717; color: #fff; font-size: 15px; }
.all-products:hover { transform: translateY(-3px); box-shadow: 4px 4px 0 #171717; }
.concern-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 15px; }
.concern-card { min-width: 0; min-height: 330px; padding: 20px; display: flex; flex-direction: column; position: relative; overflow: hidden; color: #171717; background: var(--card); border: 2px solid #171717; border-radius: 28px; transition: transform .24s ease, box-shadow .24s ease; }
.concern-card::before { content: ''; position: absolute; width: 142px; height: 142px; right: -35px; top: 40px; border-radius: 50%; background: var(--accent); opacity: .92; }
.concern-card:nth-child(2), .concern-card:nth-child(4) { transform: translateY(12px); }
.concern-card:hover { transform: translateY(-6px) rotate(-1deg); box-shadow: 7px 7px 0 #171717; }
.concern-card:nth-child(2):hover, .concern-card:nth-child(4):hover { transform: translateY(5px) rotate(1deg); }
.concern-card.dark { color: #fff; }
.card-meta { position: relative; z-index: 1; display: flex; align-items: center; justify-content: space-between; font-size: 10px; font-weight: 850; }
.card-meta > span { width: 28px; height: 28px; display: grid; place-items: center; background: rgba(255,255,255,.75); color: #171717; border: 1.5px solid #171717; border-radius: 50%; }
.card-meta em { padding: 6px 9px; border: 1px solid currentColor; border-radius: 999px; font-style: normal; font-size: 8px; letter-spacing: .08em; }
.concern-icon { position: absolute; z-index: 1; top: 48px; right: 6px; width: 150px; height: 150px; object-fit: contain; transform: rotate(5deg); filter: drop-shadow(3px 5px 0 rgba(23,23,23,.14)); pointer-events: none; }
.concern-card:nth-child(2) .concern-icon { width: 158px; height: 158px; right: 1px; }
.concern-card:nth-child(3) .concern-icon { width: 142px; height: 142px; right: 8px; }
.card-copy { position: relative; z-index: 1; margin-top: auto; }
.card-copy small { display: block; margin-bottom: 5px; font-size: 10px; font-weight: 750; opacity: .68; }
.card-copy h3 { font-size: 27px; line-height: 1.1; letter-spacing: -.055em; font-weight: 850; }
.card-copy p { min-height: 38px; margin-top: 9px; font-size: 12px; line-height: 1.5; font-weight: 600; opacity: .74; }
.ingredient-list { position: relative; z-index: 1; display: flex; flex-wrap: wrap; gap: 5px; margin-top: 13px; }
.ingredient-list span { padding: 5px 8px; border-radius: 999px; background: rgba(255,255,255,.62); color: #171717; font-size: 9px; font-weight: 800; }
.dark .ingredient-list span { background: rgba(255,255,255,.16); color: #fff; }
.card-action { position: relative; z-index: 1; display: flex; align-items: center; justify-content: space-between; margin-top: 17px; padding-top: 13px; border-top: 1px solid currentColor; font-size: 11px; font-weight: 850; }
.card-action b { font-size: 17px; }
@media (max-width: 900px) {
  .hero { min-height: 600px; }.hero-inner { min-height: 600px; }.hero-bg { object-position: 68% center; }.hero-shade { background: rgba(248,245,235,.78); }
  .concern-grid { grid-template-columns: repeat(2, 1fr); }
  .concern-card:nth-child(2), .concern-card:nth-child(4) { transform: none; }
  .concern-card:nth-child(2):hover, .concern-card:nth-child(4):hover { transform: translateY(-6px) rotate(1deg); }
}
@media (max-width: 600px) {
  .hero-inner { padding-top: 60px; align-items: start; }.hero h1 { font-size: 43px; }.hero-content > p br { display: none; }.trust-row { margin-top: 50px; flex-direction: column; gap: 8px; }.trust-row span { border: 0; padding: 0; }
  .category-ticker > div { justify-content: flex-start; gap: 18px; }
  .category-inner { padding: 62px 18px 72px; }
  .category-heading { align-items: flex-start; flex-direction: column; gap: 20px; }
  .category-heading h2 { font-size: 32px; }
  .concern-grid { grid-template-columns: 1fr; }
  .concern-card { min-height: 300px; }
}
</style>

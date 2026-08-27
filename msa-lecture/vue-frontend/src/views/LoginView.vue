<template>
  <div class="auth-page">
    <aside class="story-panel">
      <router-link to="/" class="brand"><span>✦</span><strong>VITA:NEXUS</strong></router-link>

      <div class="story-copy">
        <span class="eyebrow">나를 위한 건강 추천</span>
        <h1>{{ showRegister ? '나를 알아가는\n첫 번째 질문' : '오늘의 나에게,\n꼭 맞는 건강 구독' }}</h1>
        <p>{{ showRegister ? '간단한 관심사 입력으로 더 나다운 추천을 시작해 보세요.' : '관심 건강 영역과 선택 이력을 연결해 매일 더 정교해지는 제품 큐레이션을 만나보세요.' }}</p>
      </div>

      <div v-if="!showRegister" class="preview-card">
        <div class="preview-head"><span>나의 추천 기준</span><b>분석 완료</b></div>
        <div class="preview-body"><div class="match-ring"><strong>92</strong><small>적합도</small></div><div><span>가장 관심 있는 건강</span><h3>활력 · 체력 케어</h3><p>멀티비타민과 프로폴리스를<br>우선 추천하고 있어요.</p></div></div>
        <div class="preview-tags"><i>활력·면역 92%</i><i>눈 건강 74%</i><i>간 건강 48%</i></div>
      </div>

      <ul v-else class="benefit-list"><li>관심 건강 영역 기반 추천</li><li>선택할수록 정교해지는 큐레이션</li><li>한눈에 관리하는 건강 구독</li></ul>
      <small class="copyright">비타넥서스 건강 맞춤 추천 서비스</small>
    </aside>

    <main class="form-panel">
      <div class="auth-box fade-in-up">
        <button v-if="showRegister" class="back-button" @click="goBack">← {{ registerStep === 2 ? '기본 정보로' : '로그인으로' }}</button>
        <router-link v-else to="/" class="back-button">← 홈으로</router-link>

        <template v-if="!showRegister">
          <span class="kicker">로그인</span>
          <h2>다시 만나 반가워요</h2>
          <p class="form-desc">로그인하고 오늘의 맞춤 추천과 건강 구독을 확인하세요.</p>

          <button v-if="!oauthReady" class="oauth-button" @click="handleOAuth"><span class="oauth-icon">V</span><strong>이메일로 로그인하기</strong><i>→</i></button>
          <form v-else class="credential-form" method="post" action="/auth-login">
            <label>이메일<input name="username" type="email" autocomplete="username" placeholder="가입한 이메일을 입력하세요" required autofocus></label>
            <label>비밀번호<input name="password" type="password" autocomplete="current-password" placeholder="비밀번호를 입력하세요" required></label>
            <p v-if="loginError" class="error-message">이메일 또는 비밀번호가 올바르지 않습니다.</p>
            <button class="oauth-button" type="submit"><span class="oauth-icon">V</span><strong>로그인</strong><i>→</i></button>
          </form>
          <div class="secure-note"><span>✓</span><p>OAuth2 기반의 안전한 로그인<br><small>비밀번호는 안전하게 보호됩니다.</small></p></div>

          <div class="divider"><i></i><span>VitaNexus가 처음이신가요?</span><i></i></div>
          <button class="register-button" @click="startRegister">회원가입</button>
          <p class="terms">로그인하면 서비스 이용약관 및 개인정보 처리방침에 동의하게 됩니다.</p>
        </template>

        <template v-else>
          <div class="step-header"><div><span class="kicker">회원가입</span><h2>{{ registerStep === 1 ? '기본 정보를 알려주세요' : '어떤 건강을 챙기고 싶나요?' }}</h2></div><strong>{{ registerStep }} / 2</strong></div>
          <div class="progress"><i :style="{ width: `${registerStep * 50}%` }"></i></div>

          <form v-if="registerStep === 1" class="form" @submit.prevent="nextStep">
            <div class="customer-note"><span>○</span><div><strong>개인 맞춤 웰니스 계정</strong><small>가입 후 관심 건강 영역에 맞는 제품을 추천해 드려요.</small></div></div>
            <div class="field-row"><label>이름<input v-model.trim="registerForm.name" type="text" placeholder="홍길동" required></label><label>이메일<input v-model.trim="registerForm.email" type="email" placeholder="user@example.com" required></label></div>
            <label>비밀번호<input v-model="registerForm.password" type="password" placeholder="8자 이상 입력해 주세요" minlength="8" required></label>
            <p v-if="error" class="error-message">{{ error }}</p>
            <button class="primary-full">맞춤 정보 입력하기 <span>→</span></button>
          </form>

          <form v-else class="form profile-form" @submit.prevent="handleRegister">
            <section class="question"><div class="question-head"><strong>연령대</strong><span>추천 균형에 참고해요</span></div><div class="age-list"><button v-for="age in ageOptions" :key="age" type="button" :class="{ active: wellnessProfile.ageGroup === age }" @click="wellnessProfile.ageGroup = age">{{ age }}</button></div></section>
            <section class="question"><div class="question-head"><strong>관심 건강 영역</strong><span>최대 3개</span></div><div class="concern-list"><button v-for="item in concernOptions" :key="item.value" type="button" :class="{ active: wellnessProfile.concerns.includes(item.value) }" @click="toggleConcern(item.value)"><i>{{ item.icon }}</i><div><strong>{{ item.label }}</strong><small>{{ item.description }}</small></div><b>✓</b></button></div></section>
            <section class="question"><div class="question-head"><strong>나의 일상</strong><span>해당 항목을 모두 선택</span></div><div class="lifestyle-list"><button v-for="item in lifestyleOptions" :key="item.value" type="button" :class="{ active: wellnessProfile.lifestyles.includes(item.value) }" @click="toggleLifestyle(item.value)">{{ item.label }}</button></div></section>
            <div class="medical-note"><span>i</span><p>입력 정보는 제품 추천을 위한 참고 자료이며 의료 진단이나 처방을 대신하지 않습니다.</p></div>
            <p v-if="error" class="error-message">{{ error }}</p><p v-if="success" class="success-message">{{ success }}</p>
            <button class="primary-full" :disabled="loading">{{ loading ? '계정을 만드는 중...' : '맞춤 추천 시작하기' }}</button>
            <button type="button" class="skip-button" @click="skipProfile">나중에 입력할게요</button>
          </form>
        </template>
      </div>
    </main>
  </div>
</template>

<script setup>
import { reactive, ref } from 'vue'
import { useAuthStore } from '@/store/auth.js'
import { authApi } from '@/api/auth.js'
import { concernOptions, lifestyleOptions, saveWellnessProfile } from '@/utils/wellnessProfile.js'

const auth = useAuthStore()
const showRegister = ref(false); const registerStep = ref(1); const loading = ref(false); const error = ref(''); const success = ref('')
const oauthReady = ref(sessionStorage.getItem('oauth_flow_started') === '1')
const loginError = ref(new URLSearchParams(window.location.search).has('error'))
const registerForm = reactive({ name: '', email: '', password: '', role: 'STUDENT' })
const wellnessProfile = reactive({ ageGroup: '', concerns: [], lifestyles: [] })
const ageOptions = ['20대 이하', '30대', '40대', '50대 이상']

function handleOAuth() { sessionStorage.setItem('oauth_flow_started', '1'); auth.redirectToLogin() }
function startRegister() { showRegister.value = true; registerStep.value = 1; error.value = '' }
function goBack() { if (registerStep.value === 2) { registerStep.value = 1; error.value = '' } else showRegister.value = false }
function nextStep() { error.value = ''; if (!registerForm.name || !registerForm.email || registerForm.password.length < 8) { error.value = '이름, 이메일과 8자 이상의 비밀번호를 확인해 주세요.'; return } registerStep.value = 2 }
function toggleConcern(value) { const i = wellnessProfile.concerns.indexOf(value); if (i >= 0) wellnessProfile.concerns.splice(i, 1); else if (wellnessProfile.concerns.length < 3) wellnessProfile.concerns.push(value) }
function toggleLifestyle(value) { const i = wellnessProfile.lifestyles.indexOf(value); if (i >= 0) wellnessProfile.lifestyles.splice(i, 1); else wellnessProfile.lifestyles.push(value) }
function skipProfile() { wellnessProfile.ageGroup = ''; wellnessProfile.concerns.splice(0); wellnessProfile.lifestyles.splice(0); submitRegistration() }
async function handleRegister() { if (!wellnessProfile.concerns.length) { error.value = '관심 건강 영역을 하나 이상 선택하거나 나중에 입력을 눌러주세요.'; return } await submitRegistration() }
async function submitRegistration() {
  error.value = ''; success.value = ''; loading.value = true
  try {
    await authApi.register({ name: registerForm.name, email: registerForm.email, password: registerForm.password, role: registerForm.role })
    saveWellnessProfile(registerForm.email, { type: 'customer', ...wellnessProfile })
    success.value = '가입 완료! 잠시 후 로그인 화면으로 이동합니다.'
    setTimeout(() => { showRegister.value = false; registerStep.value = 1; success.value = '' }, 1600)
  } catch (e) { error.value = e.response?.data?.message || '회원가입에 실패했습니다.' } finally { loading.value = false }
}
</script>

<style scoped>
.auth-page { min-height: 100vh; display: grid; grid-template-columns: .9fr 1.1fr; background: #fbfbf7; }
.story-panel { position: relative; overflow: hidden; padding: 48px 6vw; color: #fff; background: radial-gradient(circle at 8% 4%, #587b66 0, transparent 34%), #183829; display: flex; flex-direction: column; justify-content: space-between; }
.story-panel::before { content: ''; position: absolute; width: 570px; height: 570px; border: 1px solid rgba(255,255,255,.08); border-radius: 50%; right: -310px; bottom: -130px; }
.brand { position: relative; z-index: 1; display: flex; align-items: center; gap: 10px; font: 18px Georgia, serif; letter-spacing: .11em; }.brand > span { width: 35px; height: 35px; border-radius: 50%; background: #eee4ca; color: #244b37; display: grid; place-items: center; }
.story-copy { position: relative; z-index: 1; margin-top: 55px; }.eyebrow,.kicker { font-size: 11px; font-weight: 700; letter-spacing: -.02em; color: #adc0b4; }.story-copy h1 { white-space: pre-line; font-size: clamp(40px,4.4vw,60px); line-height: 1.22; font-weight: 700; letter-spacing: -.055em; margin: 15px 0 18px; }.story-copy p { color: #bbc9c1; font-size: 14px; line-height: 1.8; max-width: 420px; }
.preview-card { position: relative; z-index: 1; width: 100%; max-width: 440px; background: rgba(245,248,242,.96); color: #24362d; padding: 20px 22px; margin: 36px 0 20px; box-shadow: 0 25px 60px rgba(0,0,0,.15); }.preview-head { display: flex; justify-content: space-between; padding-bottom: 12px; border-bottom: 1px solid #dfe5df; font-size: 7px; letter-spacing: .17em; color: #849189; }.preview-head b { background: #deece1; color: #417055; padding: 3px 7px; }.preview-body { display: flex; align-items: center; gap: 20px; padding: 20px 0; }.match-ring { width: 84px; height: 84px; border-radius: 50%; border: 8px solid #dfe7df; border-top-color: #315d46; border-right-color: #315d46; display: flex; flex-direction: column; align-items: center; justify-content: center; flex: none; }.match-ring strong { font: 25px Georgia,serif; color: #315d46; line-height: 1; }.match-ring small,.preview-body>div>span { font-size: 6px; letter-spacing: .13em; color: #929c96; }.preview-body h3 { font: 18px Georgia,'Noto Serif KR',serif; margin: 5px 0; }.preview-body p { color: #7d8881; font-size: 9px; line-height: 1.6; }.preview-tags { display: flex; gap: 5px; }.preview-tags i { font-style: normal; font-size: 7px; background: #e8eee8; color: #577060; padding: 4px 7px; }
.benefit-list { position: relative; z-index: 1; list-style: none; display: flex; flex-direction: column; gap: 11px; color: #d5dfd9; font-size: 11px; margin: 30px 0; }.benefit-list li::before { content: '✓'; margin-right: 9px; color: #e5d4a9; }.copyright { position: relative; z-index: 1; color: #789083; font-size: 7px; letter-spacing: .18em; }
.form-panel { display: grid; place-items: center; padding: 42px 6vw; overflow: auto; }.auth-box { width: 100%; max-width: 650px; }.back-button { display: block; border: 0; background: none; color: #89928d; font-size: 11px; margin-bottom: 38px; }.kicker { color: var(--color-primary); }.auth-box h2 { font-size: 30px; font-weight: 700; letter-spacing: -.045em; margin: 8px 0; }.form-desc { color: #7d8681; font-size: 13px; margin: 0 0 28px; }
.oauth-button { width: 100%; min-height: 58px; padding: 10px 15px; border: 1px solid var(--color-primary); background: var(--color-primary); color: #fff; display: grid; grid-template-columns: 34px 1fr 20px; align-items: center; text-align: left; }.oauth-button:hover { background: var(--color-primary-dark); }.oauth-icon { width: 30px; height: 30px; border-radius: 50%; display: grid; place-items: center; background: #f0e6cb; color: var(--color-primary); font: 14px Georgia,serif; }.oauth-button strong { font-size: 12px; }.oauth-button i { font-style: normal; font-size: 16px; }.secure-note { display: flex; align-items: center; justify-content: center; gap: 8px; margin-top: 13px; color: #727c76; }.secure-note>span { width: 18px; height: 18px; border-radius: 50%; background: #e9f1eb; color: #497058; display: grid; place-items: center; font-size: 8px; }.secure-note p { font-size: 9px; line-height: 1.4; }.secure-note small { color: #a0a6a2; }.divider { display: flex; align-items: center; gap: 12px; margin: 30px 0 15px; color: #969e99; font-size: 8px; }.divider i { height: 1px; background: #e1e4df; flex: 1; }.register-button { width: 100%; padding: 14px; background: transparent; color: var(--color-primary); border: 1px solid #ccd4cd; font-size: 11px; font-weight: 700; }.register-button:hover { background: #eef3ee; }.terms { text-align: center; color: #a0a6a2; font-size: 8px; margin-top: 22px; }
.credential-form { display: flex; flex-direction: column; gap: 13px; }.credential-form label { display: flex; flex-direction: column; gap: 6px; color: #647069; font-size: 11px; font-weight: 700; }.credential-form input { width: 100%; padding: 13px 14px; border: 1px solid #d6ddd7; background: #fff; font: 13px var(--font-sans); outline: none; }.credential-form input:focus { border-color: var(--color-primary); box-shadow: 0 0 0 3px #edf3ee; }.credential-form .oauth-button { margin-top: 3px; }
.step-header { display: flex; justify-content: space-between; align-items: start; }.step-header>strong { color: #89938d; font: 11px Georgia,serif; }.progress { height: 2px; background: #e1e5df; margin: 17px 0 25px; }.progress i { display: block; height: 100%; background: var(--color-primary); transition: .3s; }.form { display: flex; flex-direction: column; gap: 16px; }.form label { display: flex; flex-direction: column; gap: 6px; color: #66716b; font-size: 10px; font-weight: 700; }.form input { width: 100%; padding: 12px; border: 1px solid #d9ded8; background: #fff; color: #26342d; outline: none; font: 12px var(--font-sans); }.form input:focus { border-color: var(--color-primary); box-shadow: 0 0 0 3px #edf3ee; }.field-row { display: grid; grid-template-columns: 1fr 1fr; gap: 11px; }.customer-note { display: flex; align-items: center; gap: 12px; background: #eef3ef; border: 1px solid #dce5de; padding: 14px; }.customer-note>span { width: 32px; height: 32px; border-radius: 50%; color: #fff; background: var(--color-primary); display: grid; place-items: center; }.customer-note>div { display: flex; flex-direction: column; }.customer-note strong { font-size: 11px; }.customer-note small { color: #839087; font-size: 8px; }.primary-full { width: 100%; padding: 14px; background: var(--color-primary); color: #fff; font-size: 11px; font-weight: 800; display: flex; justify-content: center; gap: 10px; }.primary-full:hover { background: var(--color-primary-dark); }.primary-full:disabled { opacity: .6; }
.question { display: flex; flex-direction: column; gap: 9px; }.question-head { display: flex; justify-content: space-between; align-items: end; }.question-head strong { font-size: 11px; }.question-head span { color: #969e99; font-size: 8px; }.age-list,.lifestyle-list { display: flex; flex-wrap: wrap; gap: 6px; }.age-list button,.lifestyle-list button { padding: 9px 12px; border: 1px solid #d9ded8; background: #fff; color: #737d77; font-size: 9px; }.age-list button.active,.lifestyle-list button.active { background: var(--color-primary); border-color: var(--color-primary); color: #fff; }.concern-list { display: grid; grid-template-columns: 1fr 1fr; gap: 7px; }.concern-list button { position: relative; display: grid; grid-template-columns: 28px 1fr; align-items: center; padding: 11px; border: 1px solid #d9ded8; background: #fff; text-align: left; }.concern-list button>i { grid-row: 1/3; font-style: normal; color: #778b7f; font-size: 18px; }.concern-list button>div { display: flex; flex-direction: column; }.concern-list strong { font-size: 10px; }.concern-list small { color: #959d98; font-size: 7px; }.concern-list button>b { display: none; position: absolute; right: 8px; top: 7px; color: var(--color-primary); }.concern-list button.active { border-color: var(--color-primary); background: #edf3ee; }.concern-list button.active>b { display: block; }.medical-note { display: flex; gap: 9px; padding: 10px; background: #f0f1eb; color: #818984; font-size: 8px; line-height: 1.5; }.medical-note>span { width: 16px; height: 16px; border: 1px solid #9da69f; border-radius: 50%; display: grid; place-items: center; flex: none; }.skip-button { background: none; color: #87918b; font-size: 9px; text-decoration: underline; }.error-message,.success-message { padding: 9px; font-size: 9px; }.error-message { color: #ad3e37; background: #fff0ed; }.success-message { color: #316348; background: #eaf4ed; }

/* MZ visual theme */
.auth-page { background: #f7f5ff; }
.story-panel { background: radial-gradient(circle at 5% 0%, #ff7770 0, transparent 33%), #6657ef; border-right: 3px solid #171717; }
.brand > span { border-radius: 11px; border: 2px solid #171717; background: #dcff43; color: #171717; transform: rotate(-7deg); }
.preview-card { background: #dcff43; color: #171717; border: 2px solid #171717; border-radius: 22px; box-shadow: 8px 8px 0 #171717; transform: rotate(-1deg); }
.preview-head b { background: #171717; color: #dcff43; border-radius: 99px; }
.match-ring { border-color: #f5ffce; border-top-color: #6657ef; border-right-color: #6657ef; }
.form-panel { background: radial-gradient(circle at 100% 0%, #ffd9d6 0, transparent 28%), #f7f5ff; }
.oauth-button { border: 2px solid #171717; border-radius: 16px; background: #171717; color: #dcff43; }
.oauth-icon { border-radius: 9px; background: #dcff43; color: #171717; }
.register-button { background: #fff; color: #171717; border: 2px solid #171717; border-radius: 16px; }
.register-button:hover { background: #dcff43; transform: translateY(-2px); box-shadow: 4px 4px 0 #171717; }
.credential-form input, .form input { border: 2px solid #171717; border-radius: 14px; }
.customer-note { background: #dcff43; border: 2px solid #171717; border-radius: 16px; }
.age-list button, .lifestyle-list button, .concern-list button { border: 2px solid #171717; border-radius: 12px; }
.age-list button.active, .lifestyle-list button.active, .concern-list button.active { background: #c9c0ff; color: #171717; border-color: #171717; }
.primary-full { border-radius: 15px; color: #dcff43; }
@media (max-width:850px) { .auth-page { grid-template-columns: 1fr; }.story-panel { min-height: 330px; padding: 30px 25px; }.preview-card,.copyright { display: none; }.story-copy { margin-top: 38px; }.story-copy h1 { font-size: 40px; }.form-panel { padding: 38px 20px; }.back-button { margin-bottom: 25px; } }
@media (max-width:540px) { .story-panel { min-height: 270px; }.story-copy p { font-size: 11px; }.field-row,.concern-list { grid-template-columns: 1fr; }.question-head { align-items: start; flex-direction: column; gap: 2px; } }
</style>

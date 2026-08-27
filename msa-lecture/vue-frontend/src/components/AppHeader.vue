<template>
  <header class="app-header">
    <div class="header-inner">
      <router-link to="/" class="logo">
        <span class="logo-mark"><i></i><b></b></span>
        <span class="logo-copy"><strong>VITA:NEXUS</strong><small>건강 맞춤 추천</small></span>
      </router-link>

      <!-- 네비게이션 -->
      <nav class="nav-links" v-if="auth.isAuthenticated">
        <router-link to="/courses" class="nav-link" :class="{ active: $route.path.startsWith('/courses') }">제품 찾기</router-link>
        <router-link v-if="!isAdmin" to="/enrollments" class="nav-link" :class="{ active: $route.path === '/enrollments' }">나의 구독</router-link>
        <router-link to="/me" class="nav-link" :class="{ active: $route.path === '/me' }">{{ isAdmin ? '관리자 센터' : '맞춤 추천' }}</router-link>
      </nav>

      <!-- 우측 액션 -->
      <div class="header-actions">
        <template v-if="auth.isAuthenticated">
          <router-link to="/me" class="user-avatar" :title="auth.user?.name">
            {{ auth.user?.name?.charAt(0) || '?' }}
          </router-link>
          <button class="btn btn-ghost btn-sm" @click="handleLogout">로그아웃</button>
        </template>
        <template v-else>
          <router-link to="/login" class="btn btn-ghost btn-sm">로그인</router-link>
          <router-link to="/login" class="btn btn-primary btn-sm">시작하기</router-link>
        </template>
      </div>
    </div>
  </header>
</template>

<script setup>
import { useAuthStore } from '@/store/auth.js'
import { useRouter } from 'vue-router'
import { computed } from 'vue'

const auth = useAuthStore()
const router = useRouter()
const isAdmin = computed(() => auth.user?.role === 'INSTRUCTOR')

function handleLogout() {
  auth.logout()
  router.push('/')
}
</script>

<style scoped>
.app-header {
  position: sticky;
  top: 0;
  z-index: 100;
  background: rgba(255,255,255,0.94);
  backdrop-filter: blur(12px);
  border-bottom: 2px solid #171717;
}
.header-inner {
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 24px;
  height: 64px;
  display: flex;
  align-items: center;
  gap: 32px;
}
.logo {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-shrink: 0;
}
.logo-mark { width: 34px; height: 34px; border-radius: 11px; background: #dcff43; border: 2px solid #171717; position: relative; display: block; transform: rotate(-7deg); }
.logo-mark i, .logo-mark b { position: absolute; display: block; width: 12px; height: 18px; background: #171717; border-radius: 100% 0 100% 0; }
.logo-mark i { left: 7px; top: 8px; transform: rotate(-20deg); }
.logo-mark b { right: 6px; top: 7px; transform: rotate(70deg); }
.logo-copy { display: flex; flex-direction: column; line-height: 1; gap: 4px; }
.logo-copy strong { font-size: 16px; letter-spacing: .04em; color: var(--color-primary-dark); font-weight: 800; }
.logo-copy small { font-size: 8px; letter-spacing: -.01em; color: var(--color-text-muted); }
.nav-links {
  display: flex;
  gap: 4px;
  flex: 1;
}
.nav-link {
  padding: 6px 14px;
  border-radius: var(--radius-md);
  font-size: 14px;
  font-weight: 500;
  color: var(--color-text-secondary);
  transition: var(--transition);
}
.nav-link:hover,
.nav-link.active {
  color: #171717;
  background: #dcff43;
}
.header-actions {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-left: auto;
}
.btn-sm {
  padding: 7px 16px;
  font-size: 13px;
}
.user-avatar {
  width: 34px;
  height: 34px;
  border-radius: 50%;
  background: #c9c0ff;
  color: #171717;
  border: 2px solid #171717;
  font-size: 13px;
  font-weight: 600;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: var(--transition);
}

@media (max-width: 720px) {
  .header-inner { padding: 0 16px; gap: 12px; }
  .logo-copy small, .nav-links { display: none; }
  .header-actions .btn-ghost { display: none; }
}
.user-avatar:hover {
  background: var(--color-primary);
  color: #fff;
}
</style>

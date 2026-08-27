export const concernOptions = [
  { value: 'EYE', label: '눈 건강', icon: '◉', description: '루테인 · 비타민A' },
  { value: 'LIVER', label: '간 건강', icon: '◒', description: '밀크씨슬 · 오메가3' },
  { value: 'BONE', label: '뼈·관절', icon: '◇', description: '칼슘 · 마그네슘' },
  { value: 'VITAL', label: '활력·체력', icon: '✦', description: '멀티비타민 · 프로폴리스' }
]

export const lifestyleOptions = [
  { value: 'SCREEN', label: '화면을 오래 봐요' },
  { value: 'FATIGUE', label: '쉽게 피로해져요' },
  { value: 'DRINK', label: '회식·음주가 잦아요' },
  { value: 'EXERCISE', label: '운동을 즐겨요' },
  { value: 'IRREGULAR', label: '식사가 불규칙해요' },
  { value: 'DESK', label: '앉아 있는 시간이 길어요' }
]

const PROFILE_PREFIX = 'vita:nexus:wellness:'
const LAST_PROFILE_KEY = 'vita:nexus:wellness:last'

export function saveWellnessProfile(email, profile) {
  if (!email || typeof window === 'undefined') return
  const value = { ...profile, email, updatedAt: new Date().toISOString() }
  window.localStorage.setItem(`${PROFILE_PREFIX}${email.toLowerCase()}`, JSON.stringify(value))
  window.localStorage.setItem(LAST_PROFILE_KEY, JSON.stringify(value))
}

export function getWellnessProfile(email) {
  if (typeof window === 'undefined') return null
  const raw = email
    ? window.localStorage.getItem(`${PROFILE_PREFIX}${email.toLowerCase()}`)
    : window.localStorage.getItem(LAST_PROFILE_KEY)
  try { return raw ? JSON.parse(raw) : null } catch { return null }
}

export function getConcernLabel(value) {
  return concernOptions.find(option => option.value === value)?.label || value
}

export function getLifestyleLabel(value) {
  return lifestyleOptions.find(option => option.value === value)?.label || value
}

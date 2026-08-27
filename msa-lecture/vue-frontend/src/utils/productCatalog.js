const CATEGORY_META = {
  BACKEND: { label: '눈 건강', short: 'EYE', accent: '#ff6259', soft: '#ffe1df', ingredient: '루테인 · 지아잔틴' },
  '백엔드': { label: '눈 건강', short: 'EYE', accent: '#ff6259', soft: '#ffe1df', ingredient: '루테인 · 지아잔틴' },
  FRONTEND: { label: '간 건강', short: 'LIVER', accent: '#5267ff', soft: '#e1e5ff', ingredient: '밀크씨슬 · 오메가3' },
  '프론트엔드': { label: '간 건강', short: 'LIVER', accent: '#5267ff', soft: '#e1e5ff', ingredient: '밀크씨슬 · 오메가3' },
  DEVOPS: { label: '뼈·관절', short: 'BONE', accent: '#00a879', soft: '#d9fff1', ingredient: '칼슘 · 마그네슘' },
  DevOps: { label: '뼈·관절', short: 'BONE', accent: '#00a879', soft: '#d9fff1', ingredient: '칼슘 · 마그네슘' },
  DATA_SCIENCE: { label: '활력·체력', short: 'VITAL', accent: '#7658e8', soft: '#e9e1ff', ingredient: '종합비타민 · 프로폴리스' },
  DATA: { label: '활력·체력', short: 'VITAL', accent: '#7658e8', soft: '#e9e1ff', ingredient: '종합비타민 · 프로폴리스' },
  '데이터': { label: '활력·체력', short: 'VITAL', accent: '#7658e8', soft: '#e9e1ff', ingredient: '종합비타민 · 프로폴리스' },
  AI: { label: '활력·체력', short: 'VITAL', accent: '#7658e8', soft: '#e9e1ff', ingredient: '종합비타민 · 프로폴리스' },
  MOBILE: { label: '데일리 케어', short: 'DAILY', accent: '#a67a8a', soft: '#f5eaf0', ingredient: '비타민B · 아연' },
  SECURITY: { label: '면역 건강', short: 'IMMUNE', accent: '#c07c45', soft: '#f8ece2', ingredient: '프로폴리스 · 아연' },
  DATABASE: { label: '장 건강', short: 'GUT', accent: '#8a8062', soft: '#f1eee5', ingredient: '유산균 · 프리바이오틱스' },
  OTHER: { label: '맞춤 케어', short: 'CARE', accent: '#607c70', soft: '#e7efeb', ingredient: '데일리 밸런스' }
}

const LEGACY_PRODUCTS = [
  { match: /spring/i, title: '아이포커스 루테인 A', category: '눈 건강', ingredient: '루테인 · 지아잔틴 · 비타민A', benefit: '디지털 일상에 지친 눈을 위한 데일리 포뮬러' },
  { match: /vue/i, title: '리버 밸런스 밀크씨슬', category: '간 건강', ingredient: '밀크씨슬 · 비타민B군', benefit: '바쁜 하루, 간 건강과 활력을 한 번에' },
  { match: /kubernetes/i, title: '본 케어 칼마디', category: '뼈·관절', ingredient: '칼슘 · 마그네슘 · 비타민D', benefit: '뼈 건강을 위한 3중 영양 밸런스' },
  { match: /docker/i, title: '프로폴리스 이뮨 쉴드', category: '활력·체력', ingredient: '프로폴리스 · 아연', benefit: '매일 채우는 항산화와 정상적인 면역 기능' },
  { match: /python/i, title: '퓨어 오메가 밸런스', category: '간 건강', ingredient: '오메가3 · 비타민E', benefit: '혈행과 기억력 개선을 위한 깨끗한 한 캡슐' },
  { match: /generative|\bai\b/i, title: '올데이 멀티비타민', category: '활력·체력', ingredient: '비타민 13종 · 미네랄 8종', benefit: '하루 한 번으로 완성하는 기초 영양 루틴' }
]

const FALLBACK_BY_LABEL = {
  '눈 건강': { title: '아이포커스 루테인 A', benefit: '디지털 일상에 지친 눈을 위한 데일리 포뮬러' },
  '간 건강': { title: '리버 밸런스 밀크씨슬', benefit: '바쁜 하루, 간 건강과 활력을 한 번에' },
  '뼈·관절': { title: '본 케어 칼마디', benefit: '뼈 건강을 위한 3중 영양 밸런스' },
  '활력·체력': { title: '올데이 멀티비타민', benefit: '하루 한 번으로 완성하는 기초 영양 루틴' }
}

const CATEGORY_BY_LABEL = Object.values(CATEGORY_META).reduce((acc, item) => {
  acc[item.label] = item
  return acc
}, {})

export const productCategories = ['전체', '눈 건강', '간 건강', '뼈·관절', '활력·체력', '데일리 케어', '면역 건강', '장 건강']

export function getCategoryMeta(category) {
  return CATEGORY_META[category] || CATEGORY_BY_LABEL[category] || CATEGORY_META.OTHER
}

export function enhanceProduct(course) {
  if (!course || typeof course !== 'object') return course

  const rawCategory = course.rawCategory || course.category
  const baseMeta = getCategoryMeta(rawCategory)
  const legacy = LEGACY_PRODUCTS.find(item => item.match.test(course.title || ''))
  const isLegacyCourse = Boolean(legacy)
  const label = legacy?.category || baseMeta.label
  const meta = getCategoryMeta(label)
  const fallback = FALLBACK_BY_LABEL[label] || FALLBACK_BY_LABEL['활력·체력']

  return {
    ...course,
    rawCategory,
    category: label,
    title: legacy?.title || course.title || fallback.title,
    description: legacy?.benefit || course.description || fallback.benefit,
    ingredient: legacy?.ingredient || meta.ingredient,
    benefit: legacy?.benefit || course.description || fallback.benefit,
    accent: meta.accent,
    softColor: meta.soft,
    categoryCode: meta.short,
    partnerName: course.instructorName || course.teacherName || 'VitaNexus Admin',
    isLegacyCourse
  }
}

export function displayRecommendationMessage(message, products = []) {
  if (!message) return products.length ? '건강 관심사와 이용 이력을 바탕으로 고른 제품이에요.' : ''
  const category = products[0]?.category
  if (message.includes('인기')) return '처음 만나는 고객님을 위해 많이 선택한 제품부터 준비했어요.'
  if (category) return `${category} 관심 이력을 바탕으로 엄선한 맞춤 제품이에요.`
  return '건강 관심사와 이용 이력을 바탕으로 고른 제품이에요.'
}

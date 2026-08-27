<template>
  <router-link :to="`/courses/${product.id}`" class="product-card">
    <div class="product-visual" :style="{ '--accent': product.accent, '--soft': product.softColor }">
      <span class="match-badge" v-if="showMatch">{{ Number(product.enrollmentCount || 0) }}명 구독 중</span>
      <span class="category-code">{{ product.categoryCode }}</span>
      <div class="bottle"><i></i><div><small>VITA</small><strong>{{ product.categoryCode }}</strong><span>DAILY FORMULA</span></div></div>
      <div class="visual-orbit"></div>
    </div>
    <div class="card-body">
      <div class="category-row"><span>{{ product.category }}</span><em>{{ product.ingredient }}</em></div>
      <h3>{{ product.title }}</h3>
      <p>{{ product.benefit }}</p>
      <div class="card-footer">
        <span>{{ product.partnerName }}</span>
        <strong>₩{{ Number(product.price || 0).toLocaleString() }}/월</strong>
      </div>
    </div>
  </router-link>
</template>

<script setup>
import { computed } from 'vue'
import { enhanceProduct } from '@/utils/productCatalog.js'

const props = defineProps({
  course: { type: Object, required: true },
  showMatch: { type: Boolean, default: false }
})

const product = computed(() => enhanceProduct(props.course))
</script>

<style scoped>
.product-card { display: flex; flex-direction: column; background: #fff; border: 2px solid #171717; border-radius: 22px; overflow: hidden; transition: .3s ease; min-width: 0; }
.product-card:hover { transform: translateY(-6px) rotate(-.5deg); box-shadow: 7px 7px 0 #171717; }
.product-visual { height: 210px; position: relative; display: grid; place-items: end center; overflow: hidden; background: radial-gradient(circle at 70% 20%, rgba(255,255,255,.9), transparent 35%), var(--soft); }
.product-visual::before { content: ''; position: absolute; width: 175px; height: 175px; border: 1px solid color-mix(in srgb, var(--accent) 22%, transparent); border-radius: 50%; right: -55px; top: -55px; }
.category-code { position: absolute; left: 15px; top: 14px; font-size: 9px; letter-spacing: .18em; color: color-mix(in srgb, var(--accent) 85%, #333); font-weight: 800; }
.match-badge { position: absolute; top: 12px; right: 12px; background: #dcff43; color: #171717; border: 1px solid #171717; border-radius: 999px; padding: 5px 8px; font-size: 8px; letter-spacing: .04em; font-weight: 900; z-index: 3; }
.bottle { position: relative; width: 96px; height: 142px; border-radius: 24px 24px 28px 28px; margin-bottom: -7px; background: #fff; border: 3px solid #171717; box-shadow: 7px 9px 0 color-mix(in srgb, var(--accent) 65%, white); z-index: 2; transform: rotate(3deg); }
.bottle > i { position: absolute; width: 64px; height: 20px; left: 13px; top: -15px; background: #171717; border-radius: 8px 8px 3px 3px; }
.bottle > div { position: absolute; left: 7px; right: 7px; top: 34px; bottom: 18px; border-radius: 14px; padding: 12px 6px; background: var(--soft); display: flex; flex-direction: column; align-items: center; text-align: center; }
.bottle small { font: 7px Georgia, serif; letter-spacing: .16em; color: #67736c; }
.bottle strong { margin-top: 15px; color: var(--accent); font: 16px Georgia, serif; }
.bottle span { margin-top: 5px; color: #8a918c; font-size: 4px; letter-spacing: .12em; }
.visual-orbit { position: absolute; width: 190px; height: 42px; bottom: -20px; border-radius: 50%; background: color-mix(in srgb, var(--accent) 22%, transparent); filter: blur(7px); }
.card-body { padding: 18px 18px 16px; display: flex; flex-direction: column; flex: 1; }
.category-row { display: flex; align-items: center; gap: 8px; min-width: 0; }
.category-row > span { color: var(--color-primary); font-size: 10px; font-weight: 800; flex-shrink: 0; }
.category-row em { color: #9a9f9b; font-size: 9px; font-style: normal; overflow: hidden; white-space: nowrap; text-overflow: ellipsis; }
.card-body h3 { font-family: Georgia, 'Noto Serif KR', serif; font-size: 18px; font-weight: 500; letter-spacing: -.02em; margin-top: 8px; }
.card-body > p { font-size: 11px; line-height: 1.55; color: #7a837e; margin: 7px 0 17px; }
.card-footer { margin-top: auto; padding-top: 13px; border-top: 1px solid #eceee9; display: flex; justify-content: space-between; align-items: center; }
.card-footer span { color: #999f9b; font-size: 9px; max-width: 52%; overflow: hidden; white-space: nowrap; text-overflow: ellipsis; }
.card-footer strong { color: var(--color-text-primary); font-size: 14px; }
</style>

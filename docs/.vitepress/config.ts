import { TransformContext } from "vitepress"
import type { AkariThemeConfig } from "./theme/types.js"

const themeConfig: AkariThemeConfig = {
  debugInfo: true,
  nav: [
    { text: '首页', link: '/index.html' },
    { text: 'GamePriceTrail', link: '/gamepricetrail.html' },
    { text: '基岩版市场统计', link: '/bedrockvault.html' },
    { text: 'Air Cloud', link: '/aircloud.html' },
  ],
  hideFromHomeLayouts: ['home'],
  defaultColorsSet: ['#ac2b21', '#8e2fa8', '#285f9f', '#2e6c29', '#675f1a', '#2b6672'],
  baseThemeColor: '#ffffff',
  siteNotice: [
    '欢迎来到 DP 的博客',
    '记录游戏价格、基岩版市场和家庭存储项目的开发过程',],
  trackers: {
    google: { // Google Analytics, optional
      use: false,
      id: ''
    },
    matomo: { // Matomo, optional
      use: false,
      siteID: 0,
      trackerUrl: ""
    }
  },
  docSearch: { // DocSearch by Algolia, optional
    appId: '',
    indexName: '',
    apiKey: '',
    insights: true,
    placeholder: 'Search',
  },
  footer: {
    aboutMe: "我是 DP，喜欢做游戏数据工具，也在家里搭建自己的网盘。这里记录三个项目的设计和使用体验。",
    links: [
      { text: 'GitHub', link: 'https://github.com/DPswxz' },
      { text: 'VitePress', link: 'https://vitepress.dev' },
    ],
    copyRight: '©2026 DPs',
  },
  use_blur_background: false,
}

const defineConfig = { // Docs: https://vitepress.dev/reference/site-config
  
  lang: 'zh-CN', // Language, set to 'zh-CN' if you want to use Chinese
  title: "DP 的博客",
  description: "游戏数据与家庭存储的开发记录",
  assetsDir: 'blog-assets',
  sitemap: { hostname: 'https://dpswxz.com' },
  cleanUrls: false,
  themeConfig: {
    ...themeConfig
  },
  vue: {
    template: {
      compilerOptions: {
        isCustomElement: (tag: string) => tag.startsWith('mdui-')
      }
    },
  },
  vite: {
    resolve: { // If you don't like something, just replace it :)
      // alias: [
      //   {
      //     find: /^.*\/NotFound\.vue$/,
      //     replacement: './custom/NotFound.vue'
      //   },
      //   {
      //     find: /^.*\/Footer\.vue$/,
      //     replacement: './custom/Footer.vue'
      //   }
      // ]
    }
  },


  head: [
    ['link', { rel: 'icon', type: 'image/svg+xml', href: '/blog-assets/favicon.svg?v=20261021-2' }],
    ['link', { rel: 'alternate icon', type: 'image/png', sizes: '32x32', href: '/blog-assets/favicon-32.png?v=20261021-2' }],
    ['link', { rel: 'apple-touch-icon', sizes: '180x180', href: '/blog-assets/apple-touch-icon.png?v=20261021-2' }],
    [
      'link',
      { 'rel': 'preconnect', 'href': 'https://fonts.googleapis.com' }
    ],
    [
      'link',
      { 'rel': 'preconnect', 'href': 'https://fonts.gstatic.com', 'crossorigin': '' }
    ],
    [
      'link',
      { href: 'https://fonts.googleapis.com/css2?family=Noto+Sans+SC:wght@400..600&display=swap', rel: 'stylesheet' }
    ],
    // [
    //   'link',
    //   { href: 'https://fonts.googleapis.com/icon?family=Material+Icons+Outlined', rel: 'stylesheet' }
    // ],
    // [
    //   'link',
    //   { href: 'https://fonts.googleapis.com/icon?family=Material+Icons', rel: 'stylesheet' }
    // ],
  ],
  ignoreDeadLinks: false,
  appearance: false,
  lastUpdated: true,
  async transformHead(context: TransformContext) {
    context.head.push(['meta', { 'name': 'complied-time', 'content': new Date().toISOString() }])
  }
}

export default defineConfig

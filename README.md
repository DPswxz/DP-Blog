# DP 的博客

Dart 生成静态 HTML，并将浏览器交互编译成 JavaScript。页面沿用 Akari 的样式、封面、MDUI Web Components 和 GSAP 动画。发布不依赖 Vue、VitePress 或 Node 服务。

## 构建

使用 Dart 3.8 或更新版本，在项目根目录执行以下命令。

```sh
dart pub get
dart analyze bin web
dart run bin/build.dart
python3 -m http.server 4174 --bind 127.0.0.1 --directory build
```

访问 http://127.0.0.1:4174/ 查看构建结果。正式发布见 DEPLOYMENT.md。

- docs 目录下每个 Markdown 文件对应一篇文章，index.md 保留作原版参考。文章头部填写 title、description、带时区的 date 和 categorys 列表。按时间倒序显示，日期使用北京时间。
- bin/build.dart 读取文章，生成首页、正文、导航、搜索内容、目录和站点地图。
- templates 保存布局和搜索框。web/main.dart 管理交互，web/motion.dart 管理过渡动画。web/akari.css 是原版样式快照，web/blog.css 负责适配。
- web/material.min.js 是已打包的组件和动画库。仅在修改 web/material.js 或升级库时需要 npm ci 和 node_modules/.bin/esbuild web/material.js --bundle --minify --outfile=web/material.min.js。
- docs/.vitepress 保留原始模板供视觉比对，Dart 构建不读取其中的 Vue 组件。

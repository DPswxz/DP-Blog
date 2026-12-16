# 本机发布

在仓库根目录运行以下命令更新本机静态文件。

```sh
export PATH="$HOME/Desktop/Workspace/.devtools/flutter/bin/cache/dart-sdk/bin:$PATH"
dart pub get && dart run bin/build.dart && cp -R build/. "$HOME/Library/Application Support/DPBlog/dist/"
curl -I http://127.0.0.1:4173/
```

macOS 登录服务 com.dpswxz.blog 仅监听本机回环地址。局域网使用 AirCloud 的 lan-gateway.cjs 转发博客页面和 /blog-assets/，保留 /cloud/。新增文章需同步更新网关中的页面列表。网关原文件备份在同目录 lan-gateway.cjs.before-blog。

公网 Nginx 从 /var/www/dpblog 提供静态副本。更新本机后需另行同步构建目录内容至公网，并为新文章更新 /etc/nginx/sites-available/air-cloud 的路径列表。原配置备份为同目录 air-cloud.pre-blog-20261216。

原 GitHub Actions 的发布目标仍为 /var/www/akari，独立于当前域名的手动部署。

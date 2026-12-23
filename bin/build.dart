import 'dart:convert';
import 'dart:io';
import 'package:html/parser.dart';
import 'package:markdown/markdown.dart';
import 'package:yaml/yaml.dart';

String esc(String value) => const HtmlEscape().convert(value);
const colors = [
  '#ac2b21',
  '#2e6c29',
  '#285f9f',
  '#8e2fa8',
  '#675f1a',
  '#2b6672',
];

class Post {
  final String slug;
  final YamlMap meta;
  final String content;
  late final DateTime date = DateTime.parse(
    meta['date'],
  ).toUtc().add(const Duration(hours: 8));
  String get title => esc(meta['title']);
  String get path => '/$slug.html';
  String get color => colors[posts.indexOf(this) % colors.length];
  String get stamp => date.toString().substring(0, 19).replaceAll('-', '.');
  Post(this.slug, this.meta, this.content);
  String get card =>
      '''
 <div class="home-content-container"><div class="post-card-layout-container" data-color="$color">
 <mdui-card variant="filled" clickable href="$path" class="has-image post-card-layout">
 <div class="post-card"><div class="post-image-chip"><mdui-chip style="margin-left:5px">${esc(meta['categorys'][0])}</mdui-chip></div>
 <div class="post-card-content"><div class="post-card-grid"><div class="post-card-title">$title</div>
 <div class="post-card-date">${stamp.substring(2, 10)}</div>
 <div class="post-card-description"><p>${esc(meta['description'])}</p></div></div></div></div></mdui-card></div></div>''';
}

final posts = <Post>[];
void render(Post? post) {
  final nav = {
    '/': '首页',
    for (final p in posts) p.path: esc((p.meta['nav'] ?? p.meta['title']).toString()),
  };
  final path = post?.path ?? '/';
  final links = nav.entries
      .map(
        (e) =>
            '<mdui-list-item rounded href="${e.key}" ${path == e.key ? 'active' : ''}>${e.value}</mdui-list-item>',
      )
      .join();
  String toc = '', main;
  if (post == null) {
    main =
        '''<div class="content-area"><div class="top-image"><div class="top-image">
 <img src="/blog-assets/pap.png" class="opacity top-image-day" draggable="false" width="2000" height="1000" alt="">
 <img src="/blog-assets/pap-dark.png" class="top-image-night" draggable="false" width="2000" height="1000" alt="">
 </div></div><div class="sort-toolbar"><mdui-chip class="sort-chip" clickable elevated><mdui-icon-swap-vert slot="icon" class="sort-icon"></mdui-icon-swap-vert> 新日期在前</mdui-chip></div>
 ${posts.map((p) => p.card).join()}</div>''';
  } else {
    final doc = parseFragment(
      markdownToHtml(post.content, extensionSet: ExtensionSet.gitHubWeb),
    );
    for (final h in doc.querySelectorAll('h2')) {
      final label = esc(h.text);
      h.id = h.text.replaceAll(RegExp('[，、？： ]+'), '-');
      toc +=
          '<mdui-list-item rounded data-anchor="${esc(h.id)}">$label</mdui-list-item>';
      h.append(
        parseFragment(
          '<a class="header-anchor" href="#${esc(h.id)}" aria-label="链接到$label"><mdui-icon-link class="external-link"></mdui-icon-link></a>',
        ),
      );
    }
    toc =
        '<div class="toc"><div class="toc-title">Table of Contents</div><mdui-list class="toc-list">$toc</mdui-list></div>';
    main =
        '''<div class="back-button-bar"><mdui-chip class="back-chip" href="/" clickable elevated><mdui-icon-arrow-back slot="icon" class="back-icon"></mdui-icon-arrow-back> 返回首页</mdui-chip></div>
 <div variant="filled" class="post-page-background"><div class="post-page-card"><div class="noRoute post-page-img"></div>
 <div class="post-page-card-content"><div class="post-page-card-grid"><h1 class="post-page-card-title">${post.title}</h1><div class="post-page-card-date">${post.stamp}</div></div></div></div>
 <div class="noRoute post-page-content-area toc-target" id="post-content"><div class="mdui-prose"><div style="position:relative"><div>${doc.outerHtml}</div></div></div></div></div>''';
  }
  final shell = File('templates/layout.html')
      .readAsStringSync()
      .replaceAll('{{nav}}', links)
      .replaceAll('{{toc}}', toc)
      .replaceAll('{{main}}', main);
  final search = posts
      .map(
        (p) =>
            '<a class="search-result-item" hidden href="${p.path}" data-text="${esc(p.content)}"><div class="search-result-title">${p.title}</div><div class="search-result-snippet"></div></a>',
      )
      .join();
  File('build/${post?.slug ?? 'index'}.html').writeAsStringSync(
    '''<!doctype html><html lang="zh-CN"><head>
 <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
 <title>${post?.title ?? '首页'} | DP 的博客</title><meta name="description" content="${esc(post?.meta['description'] ?? '游戏数据与家庭存储的开发记录')}">
 <link rel="icon" type="image/png" sizes="16x16" href="/blog-assets/favicon-16.png?v=dp1">
 <link rel="icon" type="image/png" sizes="32x32" href="/blog-assets/favicon-32.png?v=dp1">
 <link rel="icon" type="image/svg+xml" sizes="any" href="/blog-assets/favicon.svg?v=dp1">
 <link rel="apple-touch-icon" sizes="180x180" href="/blog-assets/apple-touch-icon.png?v=dp1">
 <link rel="stylesheet" href="/blog-assets/akari.css"><link rel="stylesheet" href="/blog-assets/blog.css">
 <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Noto+Sans+SC:wght@400..600&display=swap">
 <script defer src="/blog-assets/material.min.js"></script><script defer src="/blog-assets/main.dart.js"></script></head>
 <body data-color="${post?.color ?? '#b6b6ea'}">$shell
 ${File('templates/search.html').readAsStringSync().replaceAll('{{results}}', search)}</body></html>''',
  );
}

void main() {
  for (final f in Directory('docs').listSync().whereType<File>()) {
    final name = f.uri.pathSegments.last;
    if (!name.endsWith('.md') || name == 'index.md') continue;
    final parts = f.readAsStringSync().replaceAll('\r\n', '\n').split('---\n');
    posts.add(
      Post(
        name.split('.').first,
        loadYaml(parts[1]),
        parts.skip(2).join('---\n'),
      ),
    );
  }
  posts.sort((a, b) => b.date.compareTo(a.date));
  final out = Directory('build/blog-assets')..createSync(recursive: true);
  for (final f in [
    ...Directory('docs/public/blog-assets').listSync().whereType<File>(),
    for (final name in ['material.min.js', 'akari.css', 'blog.css'])
      File('web/$name'),
  ]) {
    f.copySync('${out.path}/${f.uri.pathSegments.last}');
  }
  final compile = Process.runSync(Platform.resolvedExecutable, [
    'compile',
    'js',
    '-O2',
    '--no-source-maps',
    'web/main.dart',
    '-o',
    'build/blog-assets/main.dart.js',
  ]);
  if (compile.exitCode != 0)
    throw Exception('${compile.stdout}${compile.stderr}');
  final deps = File('build/blog-assets/main.dart.js.deps');
  if (deps.existsSync()) deps.deleteSync();
  render(null);
  posts.forEach(render);
  File('build/sitemap.xml').writeAsStringSync(
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">${['/', ...posts.map((p) => p.path)].map((p) => '<url><loc>https://dpswxz.com$p</loc></url>').join()}</urlset>',
  );
}

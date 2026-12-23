import 'dart:async';
import 'dart:js_interop';
import 'dart:math';
import 'package:web/web.dart';
import 'dart:js_interop_unsafe';
part 'motion.dart';

@JS()
external void materialTheme(String mode, String color);
@JS()
external void cardTheme(Element target, String color);
HTMLElement q(String s) => document.querySelector(s) as HTMLElement;
List<HTMLElement> all(String s) {
  final nodes = document.querySelectorAll(s);
  return List.generate(nodes.length, (i) => nodes.item(i) as HTMLElement);
}

void click(String s, void Function() action) =>
    document.querySelector(s)?.onClick.listen((_) => action());

void main() {
  final storage = window.localStorage;
  final layout = q('.layout-main');
  final root = document.documentElement!;
  if (window.navigator.platform.contains('Mac')) root.classList.add('mac');
  bool dark =
      (storage.getItem('theme_mode') ??
          (window.matchMedia('(prefers-color-scheme: dark)').matches
              ? 'dark'
              : 'light')) ==
      'dark';
  void paint() {
    materialTheme(
      dark ? 'dark' : 'light',
      dark && all('.content-area').isNotEmpty
          ? '#6c72b4'
          : document.body!.dataset['color'],
    );
    q('.mode-button').toggleAttribute('selected', dark);
    document
        .querySelector('.top-image-night')
        ?.classList
        .toggle('opacity', dark);
    document
        .querySelector('.top-image-day')
        ?.classList
        .toggle('opacity', !dark);
  }

  paint();
  for (final c in all('.post-card-layout-container')) {
    cardTheme(c, c.dataset['color']);
  }
  click('.mode-button', () {
    dark = !dark;
    storage.setItem('theme_mode', dark ? 'dark' : 'light');
    revealTheme(paint);
  });
  final drawer = q('mdui-navigation-drawer');
  click('.menu-button', () => drawer.toggleAttribute('open'));
  drawer.addEventListener(
    'open',
    ((Event e) {
      q('.menu-button').setAttribute('selected', '');
      tween(
        '.navigation-list mdui-list-item'.toJS,
        {'x': 0, 'duration': .3, 'stagger': .02, 'ease': 'power2.out'},
        {'x': -200},
      );
    }).toJS,
  );
  drawer.addEventListener(
    'close',
    ((Event e) => q('.menu-button').removeAttribute('selected')).toJS,
  );

  void sortCards(bool animate) {
    final chip = q('.sort-chip');
    final reverse = q('.sort-icon').classList.toggle('sort-reversed');
    storage.setItem('posts_reversed', reverse.toString());
    chip.lastChild!.textContent = reverse ? ' 旧日期在前' : ' 新日期在前';
    final cards = all('.home-content-container');
    final before = cards.map((e) => e.getBoundingClientRect().top).toList();
    for (final card in cards.reversed) {
      q('.content-area').appendChild(card);
    }
    if (animate && !reduced)
      for (int i = 0; i < cards.length; i++) {
        final dy = before[i] - cards[i].getBoundingClientRect().top;
        cards[i].animate(
          {
                'transform': ['translateY(${dy}px)', 'translateY(0)'],
              }.jsify()
              as JSObject,
          {'duration': 400, 'easing': 'cubic-bezier(0.4,0,0.2,1)'}.jsify()!,
        );
      }
  }

  click('.sort-chip', () => sortCards(true));
  if (storage.getItem('posts_reversed') == 'true' &&
      all('.sort-chip').isNotEmpty)
    sortCards(false);
  final dialog = q('dialog') as HTMLDialogElement;
  final input = q('dialog input') as HTMLInputElement;
  int index = 0;
  List<HTMLElement> matches = [];
  void select(int next) {
    if (matches.isEmpty) return;
    index = next % matches.length;
    for (final link in matches) {
      link.classList.toggle('search-result-selected', link == matches[index]);
    }
  }

  void filter() {
    final query = input.value.trim().toLowerCase();
    matches = [];
    for (final link in all('dialog a')) {
      final body = link.dataset['text'].replaceAll(RegExp(r'\s+'), ' ');
      final offset = body.toLowerCase().indexOf(query);
      final hit =
          query.isNotEmpty &&
          (offset >= 0 ||
              link
                  .querySelector('.search-result-title')!
                  .textContent!
                  .toLowerCase()
                  .contains(query));
      link.toggleAttribute('hidden', !hit);
      if (hit) {
        final start = max(0, offset - 16);
        link.querySelector('.search-result-snippet')!.textContent = body
            .substring(start, min(start + 70, body.length));
        matches.add(link);
      }
    }
    q('.search-empty-state').toggleAttribute('hidden', query.isNotEmpty);
    q(
      'dialog p',
    ).toggleAttribute('hidden', query.isEmpty || matches.isNotEmpty);
    select(0);
  }

  Timer? pendingClose;
  void closeSearch() {
    if (!dialog.open || pendingClose != null) return;
    dialog.classList.remove('search-active');
    if (reduced) {
      dialog.close();
      return;
    }
    pendingClose = Timer(const Duration(milliseconds: 240), () {
      pendingClose = null;
      dialog.close();
    });
  }

  void search() {
    if (pendingClose != null) {
      pendingClose!.cancel();
      pendingClose = null;
      dialog.classList.add('search-active');
      return;
    }
    if (dialog.open) {
      closeSearch();
      return;
    }
    input.value = '';
    filter();
    dialog.showModal();
    // Establish the clear backdrop before the first transition.
    q('.search-overlay').getBoundingClientRect();
    dialog.classList.add('search-active');
    input.focus();
  }

  click('.search-trigger-btn', search);
  click('.search-kbd', closeSearch);
  q('.search-overlay').onClick.listen((e) {
    if (e.target == q('.search-overlay')) closeSearch();
  });
  document.addEventListener(
    'keydown',
    ((KeyboardEvent e) {
      if ((e.metaKey || e.ctrlKey) && e.key == 'k') {
        e.preventDefault();
        search();
        return;
      }
      if (!dialog.open) return;
      if (e.key == 'Escape') {
        e.preventDefault();
        closeSearch();
      }
      if (e.key == 'ArrowDown' || e.key == 'ArrowUp') {
        e.preventDefault();
        select(index + (e.key == 'ArrowDown' ? 1 : -1));
      }
      if (e.key == 'Enter' && matches.isNotEmpty) {
        e.preventDefault();
        matches[index].click();
      }
    }).toJS,
  );
  input.onInput.listen((_) => filter());
  final notice = q('.site-notice-container');
  IntersectionObserver(
    ((
          JSArray<IntersectionObserverEntry> entries,
          IntersectionObserver observer,
        ) {
          notice.classList.toggle(
            'footer-visible',
            entries.toDart.last.isIntersecting,
          );
        })
        .toJS,
  ).observe(q('footer'));
  final text = q('.site-notice-text-container');
  final bg = q('.site-notice-background');
  notice.toggleAttribute(
    'hidden',
    (int.tryParse(storage.getItem('notice-until') ?? '') ?? 0) >
        DateTime.now().millisecondsSinceEpoch,
  );
  click('.close-sitenotice', () {
    notice.setAttribute('hidden', '');
    storage.setItem(
      'notice-until',
      DateTime.now()
          .add(const Duration(days: 3))
          .millisecondsSinceEpoch
          .toString(),
    );
    q('mdui-snackbar').setAttribute('open', '');
  });
  void resize() {
    final w = window.innerWidth;
    final width =
        min(1000, layout.clientWidth) * (.95 - max(.05 * (w - 840) / 840, 0));
    q('.container-main').style.width = '${width}px';
    root.classList.toggle('compact', width < 768);
    bg.style.width = '${text.offsetWidth + 50}px';
    bg.style.height = '${text.offsetHeight}px';
  }

  resize();
  window.addEventListener('resize', ((Event e) => resize()).toJS);
  Timer.periodic(const Duration(seconds: 5), (t) {
    if (notice.hasAttribute('hidden')) {
      t.cancel();
      return;
    }
    final label = q('.site-notice-text');
    tween(label, {'opacity': 0, 'duration': .2, 'ease': 'expo.out'});
    Timer(const Duration(milliseconds: 200), () {
      label.innerText = t.tick.isOdd ? '随手记录游戏数据工具与家庭网盘的折腾日常' : '欢迎来到 DP 的博客';
      tween(label, {'opacity': 1, 'duration': .3, 'ease': 'expo.out'});
      tween(bg, {
        'width': text.offsetWidth + 50,
        'height': text.offsetHeight,
        'duration': .3,
        'ease': 'expo.out',
      });
    });
  });
  Timer? closing;
  void menu(bool show) {
    if (show && document.querySelector('.toc-list [data-anchor]') == null)
      return;
    closing?.cancel();
    final panel = q('.mobile-toc-floating');
    q('.mobile-toc-mask').style.display = show ? 'block' : 'none';
    if (show) panel.style.display = 'block';
    final scale = 56 / min(panel.offsetWidth, panel.offsetHeight);
    final small = {
      'scale': scale,
      'borderRadius': '28px',
      'transformOrigin': 'bottom right',
    };
    if (show) {
      tween(panel, {
        'scale': 1,
        'borderRadius': '16px 16px 0 0',
        'duration': .6,
        'ease': 'expo.out',
        'overwrite': true,
      }, small);
    } else {
      tween(panel, {
        ...small,
        'duration': .25,
        'ease': 'power2.in',
        'overwrite': true,
      });
      closing = Timer(
        const Duration(milliseconds: 250),
        () => panel.style.display = 'none',
      );
    }
  }

  click(
    '.mobile-toc-fab',
    () => menu(q('.mobile-toc-floating').style.display == 'none'),
  );
  click('.mobile-toc-mask', () => menu(false));
  bindArticle(menu);
  installRoutes(paint, menu);
  click(
    '.click-to-top',
    () => tween(layout, {
      'scrollTo': {'y': 0, 'autoKill': true},
      'duration': max(1, layout.scrollTop / 2000),
      'ease': 'power2.out',
    }),
  );
  bool shown = false;
  layout.onScroll.listen((_) {
    final show = layout.scrollTop > 100;
    if (show != shown) {
      shown = show;
      for (final selector in ['.click-to-top', '.mobile-toc-fab']) {
        if (selector == '.mobile-toc-fab' &&
            document.querySelector('.toc-list [data-anchor]') == null)
          continue;
        final el = q(selector);
        if (show) {
          el.classList.add('shown');
          tween(
            el,
            {
              'scale': 1,
              'opacity': 1,
              'duration': .6,
              'ease': 'expo.out',
              'overwrite': true,
            },
            {
              'scale': selector == '.click-to-top' ? 0 : .8,
              'opacity': selector == '.click-to-top' ? 1 : 0,
            },
          );
        } else {
          tween(el, {
            'scale': 0,
            'duration': selector == '.click-to-top' ? 0.1 : 0.25,
            'ease': 'power2.in',
            'overwrite': true,
          });
          Timer(const Duration(milliseconds: 250), () {
            if (!shown) el.classList.remove('shown');
          });
        }
      }
    }
    String active = '';
    for (final h in all('h2')) {
      if (h.getBoundingClientRect().top < 155) active = h.id;
    }
    for (final item in all('[data-anchor]')) {
      item.toggleAttribute('active', active == item.dataset['anchor']);
    }
  });
}

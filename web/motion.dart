part of 'main.dart';

@JS('motion.fromTo')
external void _fromTo(JSAny target, JSAny from, JSAny to);
@JS('motion.to')
external void _to(JSAny target, JSAny to);

bool get reduced =>
    window.matchMedia('(prefers-reduced-motion: reduce)').matches;
bool get transitions => !reduced && document.has('startViewTransition');
void tween(
  JSAny target,
  Map<String, dynamic> end, [
  Map<String, dynamic>? start,
]) {
  final options = {...end, if (reduced) 'duration': 0}.jsify()!;
  if (start == null) {
    _to(target, options);
  } else {
    _fromTo(target, start.jsify()!, options);
  }
}

Future<void> revealTheme(void Function() paint) async {
  if (!transitions) {
    paint();
    return;
  }
  final rect = q('.mode-button').getBoundingClientRect();
  final x = rect.x + rect.width / 2, y = rect.y + rect.height / 2;
  final radius = sqrt(
    pow(max(x, window.innerWidth - x), 2) +
        pow(max(y, window.innerHeight - y), 2),
  );
  final vt = document.startViewTransition(paint.toJS);
  try {
    await vt.ready.toDart;
    document.documentElement!.animate(
      {
            'clipPath': [
              'circle(0 at ${x}px ${y}px)',
              'circle(${radius}px at ${x}px ${y}px)',
            ],
          }.jsify()
          as JSObject,
      {
        'duration': 200,
        'pseudoElement': '::view-transition-new(root)',
      }.jsify()!,
    );
  } catch (_) {
    /* A newer transition took over. */
  }
}

void bindArticle(void Function(bool) menu) {
  click('.back-chip', () {
    window.sessionStorage.setItem('return-card', window.location.pathname);
  });
  for (final item in all('[data-anchor]')) {
    item.onClick.listen((_) {
      menu(false);
      final id = item.dataset['anchor'];
      window.history.replaceState(null, '', '#${Uri.encodeComponent(id)}');
      final layout = q('.layout-main');
      final top =
          document.getElementById(id)!.getBoundingClientRect().top +
          layout.scrollTop -
          96;
      tween(layout, {'scrollTop': top, 'duration': .5, 'ease': 'power2.out'});
    });
  }
}

void installRoutes(void Function() paint, void Function(bool) menu) {
  final layout = q('.layout-main');
  final saved = window.sessionStorage.getItem('return-card');
  if (saved != null && all('.content-area').isNotEmpty) {
    window.sessionStorage.removeItem('return-card');
    Timer(const Duration(milliseconds: 400), () {
      for (final c in all('.post-card-layout')) {
        if (c.getAttribute('href') == saved) {
          tween(layout, {
            'scrollTop': c.getBoundingClientRect().top + layout.scrollTop - 15,
            'duration': .8,
            'ease': 'power3.out',
          });
        }
      }
    });
  }
  if (all('.post-page-background').isNotEmpty && window.location.hash.isEmpty) {
    tween(
      q('.post-page-background'),
      {
        'y': 0,
        'opacity': 1,
        'duration': .4,
        'ease': 'power2.out',
        'clearProps': 'transform',
      },
      {'y': 32, 'opacity': 0},
    );
  }
  var loading = false;
  final startingPath = window.location.pathname;
  window.addEventListener(
    'popstate',
    ((Event e) {
      if (window.location.pathname != startingPath ||
          (all('.post-page-card').isNotEmpty &&
              (startingPath == '/' || startingPath == '/index.html'))) {
        window.location.reload();
      }
    }).toJS,
  );
  for (final card in all('.post-card-layout')) {
    card.onClick.listen((event) async {
      if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey)
        return;
      event.preventDefault();
      if (loading) return;
      loading = true;
      final path = card.getAttribute('href')!;
      try {
        final response = await window.fetch(path.toJS).toDart;
        if (!response.ok) throw StateError(path);
        final doc = DOMParser().parseFromString(
          await response.text().toDart,
          'text/html',
        );
        final rect = card.getBoundingClientRect();
        void swap() {
          for (final selector in [
            '.container-main',
            '.toc-container:not(.mobile)',
            '.toc-container.mobile',
            '.navigation-list',
          ]) {
            q(selector).innerHTML = doc.querySelector(selector)!.innerHTML;
          }
          document.title = doc.title;
          document
              .querySelector('meta[name=description]')!
              .setAttribute(
                'content',
                doc
                    .querySelector('meta[name=description]')!
                    .getAttribute('content')!,
              );
          document.body!.dataset['color'] = doc.body!.dataset['color'];
          window.history.pushState(null, '', path);
          layout.scrollTop = 0;
          paint();
          bindArticle(menu);
        }

        if (transitions) {
          card.style.setProperty('view-transition-name', 'akari-post-card');
          final vt = document.startViewTransition(
            (() {
              swap();
              q(
                '.post-page-card',
              ).style.setProperty('view-transition-name', 'akari-post-card');
            }).toJS,
          );
          try {
            await vt.ready.toDart;
          } catch (_) {}
          await vt.finished.toDart;
          document.querySelector('.post-page-card')?.removeAttribute('style');
        } else {
          swap();
          final offset =
              rect.top - q('.post-page-card').getBoundingClientRect().top;
          tween(
            q('.container-main'),
            {
              'y': 0,
              'clipPath': 'inset(0 0 0 0 round 28px)',
              'duration': .65,
              'ease': 'expo.out',
              'clearProps': 'transform,clipPath',
            },
            {
              'y': offset,
              'clipPath':
                  'inset(0 0 calc(100% - ${rect.height}px) 0 round 28px)',
            },
          );
        }
      } catch (_) {
        window.location.assign(path);
      } finally {
        loading = false;
      }
    });
  }
}

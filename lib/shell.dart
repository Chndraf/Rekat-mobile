part of 'main.dart';

typedef _Tab = (String, String, IconData);
const _home = ('s02', 'Beranda', Icons.home_outlined);
const _tabs = <String, List<_Tab>>{
  's': [
    _home,
    ('s03', 'Cerita', Icons.chat_bubble_outline),
    ('s06', 'Komunitas', Icons.forum_outlined),
    ('s15a', 'Edukasi', Icons.play_circle_outline),
    ('s16a', 'Profil', Icons.person_outline),
  ],
  'p': [
    ('p01', 'Beranda', Icons.home_outlined),
    ('p02', 'Konsultasi', Icons.forum_outlined),
    ('p05', 'SOS', Icons.emergency_share_outlined),
    ('p14a', 'Dinas', Icons.hub_outlined),
    ('p11', 'Profil', Icons.person_outline),
  ],
  'di': [
    ('di01', 'Beranda', Icons.home_outlined),
    ('di02', 'Laporan', Icons.description_outlined),
    ('di04', 'Moderasi', Icons.fact_check_outlined),
    ('di06a', 'Edukasi', Icons.play_circle_outline),
    ('di09', 'Profil', Icons.person_outline),
  ],
  'pa': [
    ('pa01', 'Beranda', Icons.home_outlined),
    ('pa08', 'Edukasi', Icons.play_circle_outline),
    ('pa06a', 'Laporan', Icons.description_outlined),
    ('pa07', 'Profil', Icons.person_outline),
  ],
};

extension _Shell on _ScreenState {
  bool get hasGuide => !['a02', 'a03'].contains(id);
  bool get automaticGuide => tabs.any((tab) => tab.$1 == id);
  List<_Tab> get tabs => id.startsWith('a') ? [] : _tabs[user.role]!;
  bool get isHome => tabs.isNotEmpty && id == tabs.first.$1;
  bool get intro => id.startsWith('s01') || id == 's00location';
  bool get login => id == 'a01' || id == 'a02';
  bool get isChat => ['s05', 'p03', 'ko01'].contains(id);
  bool get isSos => RegExp(r'^(s1[1234]|p0[567]|di08)').hasMatch(id);
  Color get accent {
    if (['s16d', 's17', 'di10', 'pa07b', 'p11b'].contains(id)) {
      return const Color(0xffebb46b);
    }
    if (id == 's01b' || RegExp(r'^(s0[6789]|s10|di04)').hasMatch(id)) {
      return coral;
    }
    if (id == 's01c' || RegExp(r'^(s15|p10|di06|pa08|edu)').hasMatch(id)) {
      return const Color(0xff9b84fc);
    }
    if (['p11', 'pa07', 'di09', 'p13a', 'p13b'].contains(id)) {
      return const Color(0xffebb46b);
    }
    return blue;
  }

  Widget navigation() => Container(
    key: const ValueKey('persistent.navigation'),
    decoration: const BoxDecoration(
      color: white,
      border: Border(top: BorderSide(color: line)),
    ),
    padding: const EdgeInsets.fromLTRB(5, 6, 5, 7),
    child: Row(
      children: [
        for (final (route, label, icon) in tabs)
          Expanded(
            child: Builder(
              builder: (context) {
                final chosen = id == route;
                final color = chosen ? teal : muted;
                return Semantics(
                  selected: chosen,
                  button: true,
                  child: InkWell(
                    onTap: () {
                      if (!chosen) {
                        go(route);
                      }
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : _motionDuration,
                          curve: Curves.easeOutCubic,
                          width: 42,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: chosen ? sky : sky.withValues(alpha: 0),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: AnimatedScale(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : _motionDuration,
                            curve: Curves.easeOutCubic,
                            scale: chosen ? 1.08 : 1,
                            child: Icon(icon, size: 20, color: color),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AnimatedDefaultTextStyle(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : _motionDuration,
                            curve: Curves.easeOutCubic,
                            style: type(12, chosen ? 700 : 600, color),
                            child: Text(label),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    ),
  );
  Widget help([Widget? child]) => !hasGuide
      ? const SizedBox.shrink()
      : Tooltip(
          message: 'Panduan',
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => tour.currentState?.start(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 36, minHeight: 44),
              child: Center(
                child:
                    child ??
                    const Icon(Icons.help_outline, size: 19, color: muted),
              ),
            ),
          ),
        );
  Widget backButton() => IconButton(
    onPressed: back,
    tooltip: 'Kembali',
    style: IconButton.styleFrom(
      minimumSize: const Size.square(44),
      backgroundColor: paper,
      side: const BorderSide(color: line),
    ),
    icon: const Icon(Icons.arrow_back, size: 21, color: navy),
  );
  Widget top(String title, {Widget? lower, Widget? trailing}) {
    if (isHome) return homeHeader();
    if (id == 's16a') {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 13),
        child: Row(
          spacing: 10,
          children: [
            logo(29),
            Expanded(child: heading('Profil', 24)),
            help(),
          ],
        ),
      );
    }
    final main = tabs.where((t) => t.$1 == id).firstOrNull;
    final pose = {'s03': 3, 's06': 1, 's15a': 2}[id];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            white.withValues(alpha: .88),
            Color.lerp(white, accent, .12)!,
          ],
        ),
        border: const Border(bottom: BorderSide(color: line)),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: pose != null
            ? 7
            : main != null && lower == null
            ? 17
            : 12,
      ),
      child: stackItems([
        Row(
          spacing: 9,
          children: [
            if (main == null)
              backButton()
            else
              panel(
                id == 'p14a'
                    ? Image.asset(
                        'assets/logo-dinas-ppa.webp',
                        width: 28,
                        height: 28,
                      )
                    : Icon(main.$3, size: 21, color: id == 'p05' ? red : teal),
                radius: 12,
                pad: id == 'p14a' ? 5 : 9,
              ),
            Expanded(child: heading(title, main == null ? 18 : 22)),
            ?trailing,
            help(pose != null ? mascot(pose, 64) : null),
          ],
        ),
        ?lower,
      ], 9),
    );
  }

  Widget page(
    String title,
    List<Widget> children, {
    Widget? header,
    Widget? lower,
    Widget? trailing,
    Widget? footer,
    Widget? floating,
    Widget? full,
    double? gap,
    double? inset,
  }) {
    final splash = id == 'a01';
    final ornaments =
        !login &&
        !isChat &&
        !['s03', 'p02', 'di02', 'p14a', 'p05'].contains(id);
    final tint = accent;
    final bg = login
        ? white
        : isSos
        ? const Color(0xffeaf4ff)
        : tint == coral
        ? const Color(0xfffffaf9)
        : tint == blue
        ? paper
        : Color.lerp(white, tint, .045)!;
    final padding = inset ?? (isHome || id == 's16a' ? 19.0 : 16.0);
    final nav =
        tabs.any((t) => t.$1 == id) ||
        ['p13a', 'pa02', 'pa03', 'pa04', 'pa05'].contains(id);
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        gradient: splash
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [blue, sky, white],
              )
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  login ? white : Color.lerp(bg, tint, isHome ? .09 : .055)!,
                  bg,
                  bg,
                ],
              ),
      ),
      child: CustomPaint(
        painter: ornaments || splash || isChat
            ? _Ornaments(tint, splash: splash, chat: isChat, sos: isSos)
            : null,
        child: SafeArea(
          bottom: !nav,
          child: Stack(
            children: [
              Positioned.fill(
                child: Column(
                  children: [
                    if (!login && !intro)
                      header ?? top(title, lower: lower, trailing: trailing),
                    Expanded(
                      child:
                          full ??
                          SingleChildScrollView(
                            controller: scroll,
                            padding: EdgeInsets.fromLTRB(
                              padding,
                              isHome || id == 's16a' ? 0 : 16,
                              padding,
                              floating == null ? 24 : 104,
                            ),
                            child: stackItems(children, gap ?? 12),
                          ),
                    ),
                    ?footer,
                  ],
                ),
              ),
              if (login || intro) Positioned(top: 12, right: 14, child: help()),
              if (floating != null)
                Positioned(
                  right: 16,
                  bottom: isChat ? 82 : 32,
                  child: floating,
                ),
            ],
          ),
        ),
      ),
    );
    return _Tour(
      key: tour,
      enabled: hasGuide,
      automatic: automaticGuide,
      storageKey: flag && ['p13b', 'p14b', 'edu01'].contains(id)
          ? '$guideKey.detail'
          : guideKey,
      scroll: scroll,
      child: Scaffold(
        backgroundColor: bg,
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _TabEntrance(key: ValueKey(id), child: surface),
          ),
        ),
        bottomNavigationBar: nav
            ? ColoredBox(
                color: white,
                child: SafeArea(
                  top: false,
                  child: navigation().explain(
                    'Menu bawah',
                    'Ketuk ikon untuk berpindah halaman. Kembali ke Beranda kapan saja. Pilih Profil untuk mengelola akun.',
                    last: true,
                    radius: 8,
                    enabled: isHome,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget fitScreen(Widget content, {double inset = 24}) => LayoutBuilder(
    builder: (context, c) => SingleChildScrollView(
      controller: scroll,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: c.maxHeight),
        child: Padding(
          padding: EdgeInsets.all(inset),
          child: IntrinsicHeight(child: content),
        ),
      ),
    ),
  );
}

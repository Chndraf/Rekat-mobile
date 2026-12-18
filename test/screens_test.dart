import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rekat/main.dart';
import 'package:rekat/demo.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final ids = File('test/screens.txt').readAsLinesSync();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    demo.current = null;
  });
  test('77 original HTML screens and restricted role boundaries', () {
    expect(ids.toSet().length, 77);
    for (final a in demo.accounts) {
      expect(a.allows('p03'), a.role == 'p');
      expect(a.allows('ko01'), ['p', 'di'].contains(a.role));
      expect(a.allows('s05'), a.role == 's');
      expect(a.allows('di04'), a.role == 'di');
    }
  });
  testWidgets('Render all routes and their guides on Android phone width', (
    t,
  ) async {
    await t.runAsync(() async {
      for (final font in {
        'Instrument': 'assets/instrument-sans.ttf',
        'Fredoka': 'assets/Fredoka-Variable.ttf',
        'Mono': 'assets/red-hat-mono.ttf',
        'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      }.entries) {
        await (FontLoader(
          font.key,
        )..addFont(rootBundle.load(font.value))).load();
      }
    });
    t.view.physicalSize = const Size(360, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final id in ids) {
      demo.current = demo.accounts.where((a) => a.allows(id)).firstOrNull;
      final Object? data = switch (id) {
        'p03' || 'p04a' || 'p04b' || 'p04c' => demo.accounts[1],
        's14' => (demo.alerts.first, 'contoh'),
        'di08' ||
        'p06' ||
        'p07' ||
        's11' ||
        's12b' ||
        's13' ||
        's13b' => demo.alerts.first,
        's09' ||
        's10' ||
        's10b' ||
        'di04b' ||
        'di04c' ||
        'di04d' ||
        'di04e' => demo.stories.first,
        'di03' || 'p14c' || 'pa06b' => demo.reports.first,
        's15c' || 's15d' || 'edu01' => demo.lessons.first,
        'p10c' => (null as Lesson?, demo.lessons.first),
        _ => null,
      };
      await t.pumpWidget(
        MaterialApp(
          key: ValueKey(id),
          theme: appTheme(),
          home: Screen(id, item: data),
        ),
      );
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull, reason: id);
      if (['a02', 'a03'].contains(id)) {
        expect(find.byTooltip('Panduan'), findsNothing, reason: id);
        expect(
          find.byKey(const ValueKey('tour.next')),
          findsNothing,
          reason: id,
        );
        continue;
      }
      expect(find.byTooltip('Panduan'), findsOneWidget, reason: id);
      const primary = [
        's02',
        's03',
        's06',
        's15a',
        's16a',
        'p01',
        'p02',
        'p05',
        'p14a',
        'p11',
        'di01',
        'di02',
        'di04',
        'di06a',
        'di09',
        'pa01',
        'pa08',
        'pa06a',
        'pa07',
      ];
      const homes = ['s02', 'p01', 'di01', 'pa01'];
      if (!primary.contains(id)) {
        expect(
          find.byKey(const ValueKey('tour.next')),
          findsNothing,
          reason: id,
        );
        await t.tap(find.byTooltip('Panduan'));
        await t.pumpAndSettle();
      }
      expect(find.textContaining('Reka  •'), findsOneWidget, reason: id);
      var count = 0;
      var navbarSteps = 0;
      final next = find.byKey(const ValueKey('tour.next'));
      while (next.evaluate().isNotEmpty) {
        expect(++count, lessThan(20), reason: id);
        if (t.widget<Text>(find.byKey(const ValueKey('tour.title'))).data ==
            'Menu bawah') {
          navbarSteps++;
        }
        final rect = t.getRect(find.byKey(const ValueKey('tour.focus')));
        final card = t.getRect(find.byKey(const ValueKey('tour.coach')));
        expect(rect.width, greaterThan(5), reason: '$id, langkah $count');
        expect(rect.height, greaterThan(5), reason: '$id, langkah $count');
        expect(rect.overlaps(card), isFalse, reason: '$id, langkah $count');
        await t.tap(next);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '$id, langkah $count');
      }
      expect(count, greaterThan(0), reason: id);
      expect(navbarSteps, homes.contains(id) ? 1 : 0, reason: id);
      await t.tap(find.byTooltip('Panduan'));
      await t.pumpAndSettle();
      expect(next, findsOneWidget, reason: id);
    }
  });
  testWidgets('Login, skip onboarding, reopen guide and logout', (t) async {
    await t.pumpWidget(const Rekat());
    Future<void> tap(String text) async {
      final f = find.text(text).last;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> dismiss() async {
      final skip = find.byKey(const ValueKey('tour.skip'));
      await t.tap(
        skip.evaluate().isNotEmpty
            ? skip
            : find.byKey(const ValueKey('tour.next')),
      );
      await t.pumpAndSettle();
    }

    await t.pumpAndSettle();
    await tap('Masuk');
    await tap('Pilih akun');
    await tap('Ara');
    // A previously completed introduction must not bypass the new flow.
    await preferences.setBool('intro.putri', true);
    await tap('Masuk');
    expect(find.text('Mulai dari ceritamu'), findsOneWidget);
    expect(find.text('Boleh Reka tahu lokasimu?'), findsNothing);
    await tap('Lanjut');
    expect(find.text('Siapa yang membaca?'), findsOneWidget);
    await tap('Lanjut');
    expect(find.text('Belajar lewat video'), findsOneWidget);
    await tap('Lanjut ke izin lokasi');
    expect(find.text('Boleh Reka tahu lokasimu?'), findsOneWidget);
    await tap('Nanti saja');
    expect(find.text('Hai, Ara!'), findsOneWidget);
    final title = find.byKey(const ValueKey('tour.title'));
    String current() => t.widget<Text>(title).data!;
    expect(current(), 'Ruang Cerita');
    expect(
      t
          .getRect(find.byKey(const ValueKey('tour.focus')))
          .contains(t.getCenter(find.text('Ruang Cerita').first)),
      true,
    );
    await tap('Lanjut');
    expect(current(), 'Bantuan darurat');
    final alerts = demo.alerts.length;
    await t.tapAt(t.getCenter(find.text('SOS')));
    await t.pumpAndSettle();
    expect(demo.alerts.length, alerts);
    await t.tap(find.byTooltip('Sebelumnya'));
    await t.pumpAndSettle();
    expect(current(), 'Ruang Cerita');
    await dismiss();
    expect(preferences.getBool('tour.2.putri.s02'), true);
    await t.tap(find.byTooltip('Panduan'));
    await t.pumpAndSettle();
    expect(current(), 'Ruang Cerita');
    await dismiss();
    await tap('Profil');
    await dismiss();
    await tap('Keluar');
    expect(find.text('Masuk ke REKAT'), findsOneWidget);
  });

  testWidgets('Small phone, saved progress per account and safe restart', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final title = find.byKey(const ValueKey('tour.title'));
    final next = find.byKey(const ValueKey('tour.next'));
    Future<void> open(int account) async {
      demo.current = demo.accounts[account];
      await t.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: appTheme(),
          home: const Screen('s02'),
        ),
      );
      await t.pumpAndSettle();
    }

    await open(0);
    final scroll = t
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    final names = <String>[];
    while (next.evaluate().isNotEmpty) {
      names.add(t.widget<Text>(title).data!);
      final rect = t.getRect(find.byKey(const ValueKey('tour.focus')));
      expect(
        rect.overlaps(t.getRect(find.byKey(const ValueKey('tour.coach')))),
        isFalse,
      );
      if (names.last == 'Cerita Komunitas') {
        expect(scroll.pixels, greaterThan(0));
      }
      await t.tap(next);
      await t.pumpAndSettle();
    }
    expect(names, [
      'Ruang Cerita',
      'Bantuan darurat',
      'Komunitas',
      'Edukasi',
      'Video pilihan',
      'Cerita Komunitas',
      'Profilmu',
      'Menu bawah',
    ]);
    expect(scroll.pixels, 0);
    await open(0);
    expect(title, findsNothing);
    await open(1);
    expect(title, findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(title, findsNothing);
    expect(find.text('Hai, Ara!'), findsOneWidget);
  });
}

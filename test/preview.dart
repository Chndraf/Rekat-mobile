// Run with flutter test test/preview.dart to export local Flutter previews.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rekat/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Render Flutter reference frames', (t) async {
    t.view.physicalSize = const Size(375, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    await t.runAsync(() async {
      for (final e in {
        'Instrument': 'assets/instrument-sans.ttf',
        'Fredoka': 'assets/Fredoka-Variable.ttf',
        'Mono': 'assets/red-hat-mono.ttf',
        'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      }.entries) {
        await (FontLoader(e.key)..addFont(rootBundle.load(e.value))).load();
      }
    });
    Directory('build/preview').createSync(recursive: true);
    for (final id
        in 's00location a01 a02 s01a s02 s03 s05 s06 s15a s16a p01 p11b p14a di01 di10 pa01 p02 di04 di02'
            .split(' ')) {
      demo.current = demo.accounts
          .where((a) => a.allows(id) && (a.role != 's' || a.id == 'putri'))
          .firstOrNull;
      await preferences.setBool(
        'tour.2.${demo.current?.id ?? "guest"}.$id',
        true,
      );
      final key = GlobalKey();
      await t.pumpWidget(
        MaterialApp(
          key: ValueKey(id),
          theme: appTheme(),
          home: RepaintBoundary(key: key, child: Screen(id)),
        ),
      );
      await t.pumpAndSettle();
      await t.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 260)),
      );
      await t.pumpAndSettle();
      Future<void> capture(String name) async {
        await t.runAsync(() async {
          final scene =
              key.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final image = await scene.toImage();
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            'build/preview/$name.png',
          ).writeAsBytesSync(data!.buffer.asUint8List());
          image.dispose();
        });
      }

      await capture(id);
      if (['s02', 's06', 'p01', 'di01', 'pa01'].contains(id)) {
        await t.tap(find.byTooltip('Panduan'));
        await t.pumpAndSettle();
        for (int i = 0; i < (id == 's02' ? 9 : 2); i++) {
          final next = find.byKey(const ValueKey('tour.next'));
          if (next.evaluate().isEmpty) break;
          await t.runAsync(
            () async => Future<void>.delayed(const Duration(milliseconds: 120)),
          );
          await t.pumpAndSettle();
          await capture('tour-$id-$i');
          await t.tap(next);
          await t.pumpAndSettle();
        }
      }
    }
  });
}

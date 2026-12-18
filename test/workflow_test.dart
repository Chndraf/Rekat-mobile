import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rekat/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Only the assigned chat and moderated story cross accounts', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    Future<void> closeTour() async {
      final skip = find.byKey(const ValueKey('tour.skip'));
      final next = find.byKey(const ValueKey('tour.next'));
      if (next.evaluate().isEmpty) return;
      await t.tap(skip.evaluate().isNotEmpty ? skip : next);
      await t.pumpAndSettle();
    }

    Future<void> open(String account, String route) async {
      demo.current = demo.accounts.firstWhere((a) => a.id == account);
      await t.pumpWidget(MaterialApp(key: UniqueKey(), home: Screen(route)));
      await t.pumpAndSettle();
      await closeTour();
    }

    Future<void> tap(String label) async {
      final target = find.text(label).last;
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
      await closeTour();
    }

    const message = 'Bolehkah saya cerita?';
    const story = 'Terima kasih sudah mendengarkan.';
    await open('putra', 's05');
    await t.enterText(find.byType(TextField), message);
    await t.tap(find.byTooltip('Kirim'));
    await t.pumpAndSettle();
    await open('putri', 's05');
    expect(find.text(message), findsNothing);
    await open('guru', 'p02');
    await tap('Raka Pratama');
    expect(find.text(message), findsOneWidget);
    await open('putri', 's07');
    await t.enterText(find.byType(TextField), story);
    await tap('Kirim untuk ditinjau Dinas');
    await open('putra', 's06');
    expect(find.text(story), findsNothing);
    await open('dinas', 'di04');
    await tap('Awan');
    await t.tap(find.byType(Checkbox));
    await t.pumpAndSettle();
    await tap('Setujui tayang');
    await open('putra', 's06');
    expect(find.text(story), findsOneWidget);
    await open('dinas', 's05');
    expect(find.text('Akses terbatas'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rekat/main.dart';

void main() {
  testWidgets(
    'Every role keeps its navigation mounted across rapid tab changes',
    (tester) async {
      for (final account in demo.accounts.where((a) => a.id != 'putra')) {
        SharedPreferences.setMockInitialValues({
          for (final id in [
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
          ])
            'tour.2.${account.id}.$id': true,
        });
        preferences = await SharedPreferences.getInstance();
        demo.current = account;
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(account.id),
            theme: appTheme(),
            home: Screen(account.home),
          ),
        );
        await tester.pumpAndSettle();
        final nav = find.byKey(const ValueKey('persistent.navigation'));
        final element = tester.element(nav);
        final rect = tester.getRect(nav);
        final buttons = find.descendant(
          of: nav,
          matching: find.byType(InkWell),
        );
        for (final index in [1, 2, 1, 3, 0]) {
          await tester.tap(buttons.at(index));
          await tester.pump(const Duration(milliseconds: 50));
          expect(identical(tester.element(nav), element), isTrue);
          expect(tester.getRect(nav), rect);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        // Tabs do not build up a stack of duplicate routes.
        expect(
          tester.state<NavigatorState>(find.byType(Navigator)).canPop(),
          isFalse,
        );
      }
    },
  );
}

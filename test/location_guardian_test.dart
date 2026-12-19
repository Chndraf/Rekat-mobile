import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rekat/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const channel = MethodChannel('id.rekat/permissions');
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    demo.current = demo.accounts.first;
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
  testWidgets('Student can open photo picker and save removal', (t) async {
    const media = MethodChannel('id.rekat/profile_media');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final account = demo.current!;
    final guardian = account.guardian;
    final contact = account.contact;
    final removed = account.profilePhotoRemoved;
    addTearDown(() {
      messenger.setMockMethodCallHandler(media, null);
      account.guardian = guardian;
      account.contact = contact;
      account.profilePhotoRemoved = removed;
    });
    account.guardian = 'Wali Raka';
    account.contact = '081234567890';
    account.profilePhotoRemoved = false;
    var pickerOpened = false;
    messenger.setMockMethodCallHandler(media, (call) async {
      pickerOpened = call.method == 'pick';
      return null;
    });
    await t.pumpWidget(MaterialApp(theme: appTheme(), home: const Screen('s16d')));
    await t.pumpAndSettle();
    await t.tap(find.text('Pilih file'));
    await t.pumpAndSettle();
    expect(pickerOpened, isTrue);
    await t.tap(find.text('Hapus foto'));
    await t.pumpAndSettle();
    expect(account.profilePhotoRemoved, isFalse);
    final save = find.text('Simpan perubahan');
    await t.ensureVisible(save);
    await t.tap(save);
    await t.pumpAndSettle();
    expect(account.profilePhotoRemoved, isTrue);
  });
  test('Testing reset is scoped and runs once', () async {
    await preferences.setBool('tour.2.putra.s02', true);
    await preferences.setBool('tour.2.guru.p01', true);
    await preferences.setBool('intro.putri', true);
    await preferences.setBool('tour.2.custom.s02', true);
    await preferences.setBool('location.preference', true);
    await resetTestingWalkthroughs();
    expect(preferences.getBool('tour.2.putra.s02'), isNull);
    expect(preferences.getBool('tour.2.guru.p01'), isNull);
    expect(preferences.getBool('intro.putri'), isNull);
    expect(preferences.getBool('tour.2.custom.s02'), true);
    expect(preferences.getBool('location.preference'), true);
    await preferences.setBool('tour.2.putra.s02', true);
    await resetTestingWalkthroughs();
    expect(preferences.getBool('tour.2.putra.s02'), true);
  });
  test('Guardian phone format', () {
    expect(validGuardianPhone('081234567890'), true);
    expect(validGuardianPhone('+62 812-3456-7890'), true);
    for (final value in ['', 'abc', '081', '1234567890']) {
      expect(validGuardianPhone(value), false);
    }
  });
  for (final response in ['denied', 'approximate', 'precise', 'blocked']) {
    testWidgets('Location permission result $response and continue', (t) async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            if (call.method == 'status') return 'denied';
            return response;
          });
      await t.pumpWidget(
        MaterialApp(theme: appTheme(), home: const Screen('s00location')),
      );
      await t.pumpAndSettle();
      expect(calls, ['status']); // Permission must wait for a tap.
      expect(find.byKey(const ValueKey('tour.next')), findsNothing);
      await t.ensureVisible(find.text('Izinkan lokasi'));
      await t.tap(find.text('Izinkan lokasi'));
      await t.pumpAndSettle();
      expect(calls, ['status', 'request']);
      expect(t.takeException(), isNull);
      if (response == 'blocked') {
        await t.ensureVisible(find.text('Buka Pengaturan'));
        await t.tap(find.text('Buka Pengaturan'));
        await t.pumpAndSettle();
        expect(calls.last, 'settings');
      }
      await t.ensureVisible(
        find.text(
          ['precise', 'approximate'].contains(response)
              ? 'Lanjut'
              : 'Nanti saja',
        ),
      );
      await t.tap(
        find.text(
          ['precise', 'approximate'].contains(response)
              ? 'Lanjut'
              : 'Nanti saja',
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Hai, Raka!'), findsOneWidget);
      expect(find.text('Mulai dari ceritamu'), findsNothing);
    });
  }
  testWidgets('Student profile requires both guardian fields before saving', (
    t,
  ) async {
    final account = demo.current!;
    final oldGuardian = account.guardian, oldContact = account.contact;
    account.guardian = '';
    account.contact = '';
    addTearDown(() {
      account.guardian = oldGuardian;
      account.contact = oldContact;
    });
    await t.pumpWidget(
      MaterialApp(theme: appTheme(), home: const Screen('s16d')),
    );
    await t.pumpAndSettle();
    final fields = find.byType(TextField);
    expect(find.text('Kontak wali · wajib'), findsOneWidget);
    final save = find.text('Simpan perubahan');
    await t.ensureVisible(save);
    await t.tap(save);
    await t.pumpAndSettle();
    expect(find.text('Lengkapi Nama wali dulu.'), findsOneWidget);
    expect(account.guardian, '');
    await t.ensureVisible(fields.at(4));
    await t.enterText(fields.at(4), 'Wali Contoh');
    await t.ensureVisible(fields.at(5));
    await t.enterText(fields.at(5), 'abc');
    await t.ensureVisible(save);
    await t.tap(save);
    await t.pumpAndSettle();
    expect(account.contact, '');
    expect(find.textContaining('Periksa nomor wali.'), findsOneWidget);
  });
}

import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'demo.dart';
part 'design.dart';
part 'shell.dart';
part 'tour.dart';
part 'motion.dart';
part 'location.dart';
part 'homes.dart';
part 'student.dart';
part 'staff.dart';
part 'education.dart';
part 'account.dart';
part 'staff_profile.dart';

const navy = Color(0xff153853),
    sky = Color(0xffe1f4ff),
    cream = Color(0xfff9e8d1),
    red = Color(0xffb21740),
    lilac = Color(0xffe9e6ff);
const poses = ['menyemangati', 'menyimak', 'membaca', 'teman-cerita'];
const roles = {'p': 'Guru BK', 's': 'Siswa', 'di': 'Dinas', 'pa': 'Orang Tua'};
final demo = Demo();
late SharedPreferences preferences;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  preferences = await SharedPreferences.getInstance();
  await resetTestingWalkthroughs();
  runApp(const Rekat());
}

/// One-time reset requested for this test build. Unrelated settings survive.
Future<void> resetTestingWalkthroughs() async {
  const marker = 'testing.walkthroughReset.20261219.onboardingOrder';
  if (preferences.getBool(marker) == true) return;
  const accounts = ['putra', 'putri', 'guru', 'dinas', 'wali'];
  for (final key in preferences.getKeys().toList()) {
    if ((key.startsWith('tour.') &&
            accounts.any((id) => key.split('.').contains(id))) ||
        accounts.any((id) => key == 'intro.$id')) {
      await preferences.remove(key);
    }
  }
  await preferences.setBool(marker, true);
}

class Rekat extends StatelessWidget {
  const Rekat({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'REKAT',
    theme: appTheme(),
    home: const Screen('a01'),
  );
}

ThemeData appTheme() => ThemeData(
  pageTransitionsTheme: PageTransitionsTheme(
    builders: {
      for (final platform in TargetPlatform.values)
        platform: const _PageTransitions(),
    },
  ),
  fontFamily: "Instrument",
  colorScheme: ColorScheme.fromSeed(
    seedColor: navy,
    primary: navy,
    surface: Colors.white,
  ),
  scaffoldBackgroundColor: paper,
  dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
  textTheme: TextTheme(bodyMedium: type(14), bodyLarge: type(16)),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: teal,
      textStyle: type(13, 650),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: paper,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    hintStyle: type(14, 400, const Color(0xff67788a)),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Color(0xff67788a)),
      borderRadius: BorderRadius.circular(12),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: teal, width: 1.5),
      borderRadius: BorderRadius.circular(12),
    ),
  ),
);

class Screen extends StatefulWidget {
  const Screen(this.id, {this.item, super.key});
  final String id;
  final Object? item;
  @override
  State<Screen> createState() => _ScreenState();
}

class _ScreenState extends State<Screen> {
  String? _activeTab;
  String get id => _activeTab ?? widget.id;
  Object? get item => widget.item;
  late final Account user = demo.current!;
  final _scrolls = <String, ScrollController>{};
  ScrollController get scroll => _scrolls.putIfAbsent(id, ScrollController.new);
  final _fields = <String, Map<String, TextEditingController>>{};
  Map<String, TextEditingController> get inputs =>
      _fields.putIfAbsent(id, () => {});
  int filter = 0;
  final tour = GlobalKey<_TourState>();
  bool reveal = false, flag = false;
  Uint8List? draftProfilePhoto;
  bool draftPhotoRemoved = false, choosingProfilePhoto = false;
  String? profilePhotoFilename, profileFormError;
  String? choice;
  String get guideKey => 'tour.2.${demo.current?.id ?? "guest"}.$id';
  @override
  void dispose() {
    for (final group in _fields.values) {
      for (final controller in group.values) {
        controller.dispose();
      }
    }
    for (final controller in _scrolls.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void refresh([VoidCallback? update]) => setState(update ?? () {});
  void toast(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
  Future<void> go(String target, [Object? data, bool reset = false]) async {
    if (!target.startsWith('a') && !(demo.current?.allows(target) ?? false)) {
      toast('Akses terbatas');
      return;
    }
    if (!reset &&
        data == null &&
        tabs.any((tab) => tab.$1 == id) &&
        tabs.any((tab) => tab.$1 == target)) {
      if (target != id) {
        FocusManager.instance.primaryFocus?.unfocus();
        setState(() {
          _activeTab = target;
          filter = 0;
          flag = false;
          choice = null;
          reveal = false;
        });
      }
      return;
    }
    final route = MaterialPageRoute<void>(
      builder: (_) => Screen(target, item: data),
    );
    if (reset) {
      Navigator.of(context).pushAndRemoveUntil(route, (_) => false);
      return;
    }
    await Navigator.of(context).push(route);
    if (mounted) refresh();
  }

  void back() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      root(demo.current?.home ?? 'a02');
    }
  }

  void root(String target) => go(target, null, true);
  Widget mascot(int i, double size) => Image.asset(
    'assets/reka-${poses[i]}.png',
    key: ValueKey(i),
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
  String value(String label) => inputs[label]?.text.trim() ?? '';
  bool valid(List<String> labels) {
    for (final label in labels) {
      if (value(label).isEmpty) {
        toast('Lengkapi $label dulu.');
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (id.startsWith('a')) return auth();
    if (!user.allows(id)) {
      return const Scaffold(body: Center(child: Text('Akses terbatas')));
    }
    if ([
      's16a',
      's16b',
      's16c',
      's16d',
      'p11',
      'p11b',
      'di09',
      'di10',
      'pa07',
      'pa07b',
    ].contains(id)) {
      return profile();
    }
    if (id.startsWith('s15') ||
        id.startsWith('p10') ||
        id.startsWith('di06') ||
        id == 'edu01' ||
        id == 'pa08') {
      return education();
    }
    if (['s05', 'ko01', 'p03'].contains(id)) return chat();
    if (id.startsWith('s')) return student();
    return staff();
  }
}

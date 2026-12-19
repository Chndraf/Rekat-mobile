part of 'main.dart';

// Shared tokens from theme.css. Only the wordmark uses Fredoka.
const ink = Color(0xff253746),
    muted = Color(0xff4e6071),
    teal = Color(0xff006685),
    paper = Color(0xfffafcff),
    line = Color(0xffcde2ff),
    blue = Color(0xff60c3ee),
    peach = Color(0xffffe8dd),
    blush = Color(0xfffff4f5),
    coral = Color(0xfff18474),
    dangerLine = Color(0xffffbfcb),
    mist = Color(0xffe8f2f8),
    white = Colors.white;
const skyGradient = LinearGradient(
  colors: [Color(0xffd5f3ff), Color(0xff83d6fb)],
);
const softShadow = BoxShadow(
  color: Color(0x0b153853),
  blurRadius: 14,
  offset: Offset(0, 4),
);
TextStyle type(double size, [double weight = 400, Color color = ink]) =>
    TextStyle(
      fontFamily: 'Instrument',
      fontSize: size,
      color: color,
      fontWeight: weight >= 680
          ? FontWeight.w700
          : weight >= 600
          ? FontWeight.w600
          : FontWeight.w400,
      fontVariations: [FontVariation('wght', weight)],
      height: size >= 18
          ? 1.24
          : weight >= 600
          ? 1.34
          : 1.5,
      letterSpacing: size >= 20 ? -size * .025 : 0,
    );
Widget heading(String title, [double size = 17]) =>
    Text(title, style: type(size, size == 16 ? 650 : 700));
Widget small(String s, [Color color = muted]) =>
    Text(s, style: type(12, 400, color));
Widget mono(String s) => Text(s, style: type(12).copyWith(fontFamily: 'Mono'));
Widget wordmark(double size) => Text(
  'REKAT',
  style: type(
    size,
    600,
    navy,
  ).copyWith(fontFamily: 'Fredoka', letterSpacing: -size * .025),
);
Widget logo(double size) =>
    Image.asset('assets/logo-rekat.png', width: size, height: size);
Widget wave(double size) => SvgPicture.asset('assets/reka.svg', width: size);
Widget dinasOutlineIcon(double size, {Color color = teal}) => SvgPicture.asset(
  'assets/logo-dinas-ppa-outline.svg',
  width: size,
  height: size,
  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  excludeFromSemantics: true,
);
Widget tag(String label, [Color bg = sky, Color fg = navy]) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
  decoration: BoxDecoration(borderRadius: BorderRadius.circular(40), color: bg),
  child: Text(label, style: type(12, 650, fg)),
);
Widget badgeIcon(
  IconData icon, {
  Color bg = sky,
  Color fg = teal,
  double size = 44,
  double radius = 14,
}) => Container(
  alignment: Alignment.center,
  width: size,
  height: size,
  decoration: BoxDecoration(
    color: bg,
    borderRadius: BorderRadius.circular(radius),
  ),
  child: Icon(icon, color: fg, size: 21),
);
Widget portrait(String name, double size, {bool agency = false}) => Container(
  width: size,
  height: size,
  padding: const EdgeInsets.all(2),
  decoration: const BoxDecoration(color: white, shape: BoxShape.circle),
  child: ClipOval(
    child: Image.asset(
      agency ? 'assets/logo-dinas-ppa.webp' : 'assets/$name.png',
      fit: BoxFit.cover,
    ),
  ),
);
Widget panel(
  Widget child, {
  Color color = white,
  Color? border = line,
  Gradient? gradient,
  double radius = 20,
  double pad = 16,
  VoidCallback? tap,
  bool shadow = false,
}) => Container(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(radius),
    boxShadow: shadow ? const [softShadow] : null,
  ),
  child: Material(
    color: color,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border == null ? BorderSide.none : BorderSide(color: border),
    ),
    child: Ink(
      decoration: BoxDecoration(gradient: gradient),
      child: InkWell(
        onTap: tap,
        child: Padding(padding: EdgeInsets.all(pad), child: child),
      ),
    ),
  ),
);
Widget stackItems(List<Widget> items, [double gap = 12]) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: gap,
  children: items,
);
Widget box(
  List<Widget> children, {
  Color color = white,
  VoidCallback? tap,
  double pad = 16,
  double gap = 10,
}) => panel(stackItems(children, gap), pad: pad, color: color, tap: tap);
Widget info(String title, String text, [Color color = white]) =>
    box([heading(title), Text(text)], color: color);
Widget notice(
  String text, {
  IconData icon = Icons.lock_outline,
  Color color = sky,
}) => panel(
  Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 9,
    children: [
      Icon(icon, color: teal, size: 17),
      Expanded(child: Text(text, style: type(13, 400, navy))),
    ],
  ),
  color: color,
  radius: 14,
  pad: 12,
  border: color == mist ? null : line,
);
Widget tile(
  String title,
  String subtitle,
  IconData icon,
  VoidCallback tap, [
  Color color = white,
]) => panel(
  Row(
    spacing: 12,
    children: [
      badgeIcon(icon, bg: color == white ? sky : white),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            heading(title, 16),
            if (subtitle.isNotEmpty)
              Text(
                subtitle,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: type(12, 400, muted),
              ),
          ],
        ),
      ),
      const Icon(Icons.chevron_right, color: navy, size: 18),
    ],
  ),
  color: color,
  pad: 13,
  tap: tap,
);
Widget action(
  String label,
  VoidCallback tap, {
  Color color = navy,
  IconData? icon,
  bool arrow = false,
  double radius = 15,
  double height = 48,
  Color? fg,
}) {
  final textColor =
      fg ??
      (color == navy || color == red
          ? white
          : color == white
          ? navy
          : ink);
  return FilledButton(
    onPressed: tap,
    style: FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: textColor,
      minimumSize: Size(0, height),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      side: color == white ? const BorderSide(color: line) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) Icon(icon, size: 18, color: textColor),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: type(14, 650, textColor),
          ),
        ),
        if (arrow) Icon(Icons.arrow_forward, color: textColor, size: 16),
      ],
    ),
  );
}

Widget button(String label, VoidCallback tap, [Color color = navy]) =>
    action(label, tap, color: color);

extension _Components on _ScreenState {
  Widget next(String label, String target, [Object? data]) =>
      button(label, () => go(target, data));
  Widget link(
    String title,
    String route,
    IconData icon, [
    String sub = '',
    Color color = white,
    Object? data,
  ]) => tile(title, sub, icon, () => go(route, data), color);
  Widget field(
    String label, {
    String initial = '',
    int lines = 1,
    int? limit,
    bool password = false,
    String? hint,
    String? caption,
  }) => stackItems([
    Text(caption ?? label, style: type(12, 650)),
    TextField(
      controller: inputs.putIfAbsent(
        label,
        () => TextEditingController(text: initial),
      ),
      keyboardType: label == 'Email'
          ? TextInputType.emailAddress
          : lines == 1
          ? TextInputType.text
          : TextInputType.multiline,
      style: type(14),
      minLines: lines,
      maxLines: lines == 1 ? 1 : null,
      maxLength: limit,
      obscureText: password && !reveal,
      decoration: InputDecoration(
        hintText: hint,
        suffixIcon: password
            ? IconButton(
                onPressed: () {
                  reveal = !reveal;
                  refresh();
                },
                icon: Icon(
                  reveal
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 17,
                  color: muted,
                ),
              )
            : null,
      ),
    ),
  ], 4).explain(caption ?? label, fieldTip(label), radius: 12);

  String fieldTip(String label) => switch (label) {
    'Email' =>
      id == 'a03'
          ? 'Gunakan alamat email akun sekolahmu.'
          : 'Masukkan email yang terdaftar di sekolah.',
    'Kata sandi' =>
      id == 'a03'
          ? 'Gunakan sedikitnya delapan karakter untuk kata sandimu.'
          : 'Masukkan kata sandi. Ketuk ikon mata untuk memeriksa ejaan, lalu sembunyikan lagi.',
    'Nama lengkap' =>
      'Masukkan nama lengkap sesuai data sekolah. Nama ini muncul di profil.',
    'Nama samaran' =>
      'Pilih nama panggilan yang tidak membocorkan identitasmu. Nama ini tampil di Komunitas.',
    'Kelas' =>
      'Isi kelasmu, misalnya XI B. Kelas hanya untuk profil, jangan cantumkan di cerita publik.',
    'Nama orang tua' || 'Nama wali' =>
      'Isi nama wali agar dapat dihubungi bila diperlukan. Kontak ini tidak menghubungkan akun orang tua.',
    'No. telp orang tua' || 'Telepon wali' =>
      'Isi nomor wali yang dapat dihubungi, dengan format 08 atau +62. Nomor ini tidak tampil di Komunitas.',
    'Nomor telepon' => 'Isi nomor telepon aktif agar kamu dapat dihubungi.',
    'Cerita' =>
      'Mulai dari satu kejadian atau perasaan. Tersedia 600 karakter. Hindari nama, kelas, sekolah, dan nomor telepon.',
    'Komentar' =>
      'Tulis dukungan dengan nama samaran. Misalnya, “Terima kasih sudah berani cerita.”',
    'Alasan laporan' =>
      'Jelaskan bagian yang membuatmu tidak nyaman agar moderator tahu apa yang perlu diperiksa.',
    'Judul materi' =>
      'Berikan judul yang membantu pembaca mengenali topik pelajaran.',
    'Ringkasan' =>
      id.startsWith('p14')
          ? 'Jelaskan situasi dan arahan yang dibutuhkan. Hindari identitas siswa, kutipan chat, dan bukti pribadi.'
          : id == 'p13b'
          ? 'Ringkas perkembangan anak dan saran untuk keluarga tanpa menyalin chat.'
          : 'Tulis inti pelajaran dengan bahasa yang sesuai untuk pembaca pilihan Anda.',
    'Pertanyaan' => 'Buat satu pertanyaan singkat berdasarkan materi di atas.',
    'Jawaban benar' =>
      'Masukkan kunci jawaban yang akan digunakan untuk memeriksa kuis.',
    'Pilihan lain' =>
      'Tambahkan satu pilihan berbeda agar pembaca bisa menguji pemahamannya.',
    'Catatan' =>
      'Catat hal penting dan langkah berikutnya untuk Guru BK. Catatan ini terpisah dari laporan untuk wali.',
    'Hasil penyamaran' =>
      'Ganti nama, kelas, alamat, dan petunjuk identitas. Pertahankan maksud cerita penulis.',
    'Alasan untuk penulis' =>
      'Jelaskan alasan keputusan Anda dan bagian yang perlu diperbaiki dengan bahasa yang menghargai penulis.',
    'Judul' => 'Beri judul singkat yang menggambarkan tujuan laporan.',
    'Jawaban' =>
      'Sampaikan arahan resmi Dinas untuk Guru BK. Balasan ini akan muncul di detail laporan.',
    _ => 'Lengkapi kolom ini sebelum menyimpan.',
  };
  Widget filters(List<String> names) =>
      Row(
        spacing: 6,
        children: [
          for (final (i, name) in names.indexed)
            Expanded(
              flex: name.length + 9,
              child: panel(
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 42),
                  child: Center(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: type(12, 650, i == filter ? ink : muted),
                    ),
                  ),
                ),
                pad: 0,
                color: i == filter ? blue : white,
                border: i == filter ? blue : line,
                radius: 13,
                tap: () {
                  filter = i;
                  refresh();
                },
              ),
            ),
        ],
      ).explain('Filter', switch (id) {
        'di04' =>
          'Pilih antrean yang menunggu pemeriksaan, dilaporkan, atau sudah ditinjau. Angka menunjukkan jumlah cerita.',
        'p05' => 'Lihat permintaan yang ditugaskan dan status pemuatannya.',
        'p14a' || 'di02' =>
          'Tampilkan semua laporan atau saring berdasarkan ada tidaknya jawaban Dinas.',
        _ =>
          'Tampilkan semua materi atau fokus pada draf dan materi yang sudah terbit.',
      }, radius: 13);
  Widget hero(String title, String subtitle, int pose, [Widget? action]) =>
      panel(
        Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [heading(title, 24), Text(subtitle), ?action],
              ),
            ),
            Flexible(flex: 2, child: mascot(pose, 126)),
          ],
        ),
        gradient: skyGradient,
        radius: 28,
        border: null,
      );
}

/// Paints the corner ornaments behind content. Coordinates are logical pixels.
class _Ornaments extends CustomPainter {
  const _Ornaments(
    this.tint, {
    this.splash = false,
    this.chat = false,
    this.sos = false,
  });
  final Color tint;
  final bool splash, chat, sos;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint();
    canvas.clipRect(Offset.zero & size);
    if (splash) {
      canvas.drawCircle(
        Offset(w - 32, 32),
        96,
        p..color = white.withValues(alpha: .30),
      );
      canvas.drawCircle(
        const Offset(16, 192),
        64,
        p..color = cream.withValues(alpha: .60),
      );
      return;
    }
    if (!chat) {
      canvas.drawCircle(
        Offset(w - 16, 30),
        106,
        p..color = tint.withValues(alpha: .17),
      );
      for (double x = 10; x < 176; x += 13) {
        for (double y = 6; y < 220; y += 13) {
          final fade = (1 - (x * x + y * y) / 54000).clamp(0.0, 1.0);
          canvas.drawCircle(
            Offset(w - x, y),
            1.55,
            p..color = tint.withValues(alpha: .47 * fade),
          );
        }
      }
    }
    final center = sos || chat ? Offset(0, h - 6) : Offset(0, h * .75);
    for (double x = 1; x < (chat ? w : 260); x += 15) {
      for (double y = 0; y < (chat ? 218 : 310); y += 15) {
        canvas.drawCircle(
          Offset(x, h - y),
          1.5,
          p..color = tint.withValues(alpha: .28 * (chat ? 1 : 1 - x / 260)),
        );
      }
    }
    if (!chat && !sos) {
      canvas.drawOval(
        Rect.fromCenter(center: center, width: 210, height: 98),
        p..color = tint.withValues(alpha: .15),
      );
    }
    p.style = PaintingStyle.stroke;
    p.strokeWidth = chat ? 1 : 2;
    for (int i = 0; i < (chat || sos ? 8 : 2); i++) {
      final r = chat
          ? 17.0 + 19 * i
          : sos
          ? 22.0 + 34 * i
          : 129.0 + 28 * i;
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: r * 2,
          height: r * (chat || sos ? 2 : 1),
        ),
        p..color = tint.withValues(alpha: .26 - i * .026),
      );
    }
  }

  @override
  bool shouldRepaint(_Ornaments old) =>
      old.tint != tint ||
      old.splash != splash ||
      old.chat != chat ||
      old.sos != sos;
}

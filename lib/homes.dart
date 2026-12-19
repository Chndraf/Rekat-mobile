part of 'main.dart';

extension _Homes on _ScreenState {
  Widget homeHeader() {
    final role = user.role;
    final parent = role == 'pa';
    final student = role == 's';
    return Padding(
      padding: const EdgeInsets.fromLTRB(19, 20, 19, 15),
      child: Row(
        spacing: 8,
        children: [
          logo(32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (parent) heading('Rumah REKAT', 18) else wordmark(20),
                if (!student)
                  small(
                    parent
                        ? 'Halo, ${user.name}'
                        : role == 'p'
                        ? 'Guru BK'
                        : 'Dinas Perlindungan Anak',
                  ),
              ],
            ),
          ),
          if (student)
            help(
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  const Icon(Icons.help_outline, size: 18, color: ink),
                  Text('Panduan', style: type(12, 650)),
                ],
              ),
            )
          else
            help(),
          if (role == 'p' || role == 'di')
            IconButton.filled(
              onPressed: () => go(role == 'p' ? 'p12' : 'di07'),
              tooltip: 'Notifikasi',
              style: IconButton.styleFrom(
                backgroundColor: white,
                foregroundColor: navy,
                minimumSize: const Size.square(42),
              ),
              icon: const Badge(
                backgroundColor: red,
                child: Icon(Icons.notifications_none, size: 22),
              ),
            ).explain(
              'Notifikasi',
              'Buka lonceng untuk memeriksa pemberitahuan terbaru.',
              last: true,
              radius: 22,
            ),
          if (role != 'di')
            InkWell(
              onTap: () => go(tabs.last.$1),
              child: role == 'p' || (student && user.profilePhoto != null)
                  ? profileAvatar(
                      44,
                      user.profilePhoto,
                      user.profilePhotoRemoved,
                    )
                  : CircleAvatar(
                      backgroundColor: cream,
                      radius: 22,
                      child: heading(user.name.characters.first, 16),
                    ),
            ).explain(
              'Profilmu',
              'Ketuk foto atau inisial ini untuk memeriksa data akun, memperbarui profil, atau keluar.',
              last: true,
              radius: 22,
            ),
        ],
      ),
    );
  }

  Widget service(
    String name,
    String target,
    Color tint,
    Widget graphic, {
    double height = 120,
  }) => Expanded(
    child: panel(
      ConstrainedBox(
        constraints: BoxConstraints(minHeight: height - 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            graphic,
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: type(16, 650).copyWith(height: 1.22),
                  ),
                ),
                const Icon(Icons.chevron_right, size: 17, color: navy),
              ],
            ),
          ],
        ),
      ),
      tap: () => go(target),
      border: null,
      color: tint,
    ).explain(name, _serviceTips[target]!),
  );
  Widget section(String title, String label, String route) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Flexible(child: heading(title, 16)),
      InkWell(
        onTap: () => go(route),
        child: Text(label, style: type(12, 650, teal)),
      ),
    ],
  );
  Widget studentHome() {
    final name = user.name.split(' ').first;
    final story = demo.stories.where((s) => s.status == 'Tayang').firstOrNull;
    return page('Beranda', [
      panel(
        Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SvgPicture.asset(
                'assets/clouds.svg',
                fit: BoxFit.fitWidth,
              ),
            ),
            Container(
              constraints: const BoxConstraints(minHeight: 185),
              padding: const EdgeInsets.fromLTRB(20, 15, 12, 15),
              child: Row(
                spacing: 6,
                children: [
                  Expanded(
                    flex: 52,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hai, $name!', style: type(28, 700, navy)),
                        const SizedBox(height: 4),
                        Text('Mau cerita hari ini?', style: type(16)),
                        const SizedBox(height: 12),
                        action(
                          'Ruang Cerita',
                          () => go('s03'),
                          icon: Icons.chat_bubble_outline,
                          radius: 16,
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    flex: 48,
                    child: Transform.translate(
                      offset: const Offset(0, 6),
                      child: wave(146),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        gradient: skyGradient,
        radius: 28,
        border: null,
        pad: 0,
      ).explain(
        'Ruang Cerita',
        'Hai, $name! Kalau ada yang mengganjal, mulai dari sini. Ketuk Ruang Cerita untuk ngobrol pribadi dengan Bu Debby, Guru BK kamu.',
        radius: 28,
      ),
      panel(
        Row(
          spacing: 12,
          children: [
            Container(
              height: 42,
              width: 63,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: red,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text('SOS', style: type(16, 700, white)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bantuan darurat', style: type(16, 650, red)),
                  small(
                    'Minta bantuan saat kamu membutuhkannya',
                    const Color(0xff68001a),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 16, color: red),
          ],
        ),
        pad: 13,
        color: blush,
        border: dangerLine,
        tap: () {
          final a = Alert(user.id, DateTime.now().toString().substring(0, 16));
          demo.alerts.insert(0, a);
          go('s11', a);
        },
      ).explain(
        'Bantuan darurat',
        'Gunakan SOS saat membutuhkan pertolongan. Setelah membuat permintaan, periksa status dan langkah berikutnya.',
        radius: 21,
      ),
      Row(
        spacing: 12,
        children: [
          service(
            'Komunitas',
            's06',
            peach,
            SvgPicture.asset('assets/community.svg', width: 58),
          ),
          service(
            'Edukasi',
            's15a',
            lilac,
            SvgPicture.asset('assets/learning.svg', width: 58),
          ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: stackItems([
          section('Video pilihan', 'Lihat semua', 's15a'),
          panel(
            Row(
              spacing: 12,
              children: [
                badgeIcon(Icons.play_arrow, bg: lilac, fg: navy),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading('Cuma bercanda?', 16),
                      small('0:16 · 2 soal'),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 16, color: muted),
              ],
            ),
            pad: 12,
            tap: () => go('s15c', demo.videos.first),
          ),
        ], 8),
      ).explain(
        'Video pilihan',
        'Ketuk video untuk belajar bersama Reka, atau pilih Lihat semua untuk mencari topik lain.',
      ),
      if (story != null) ...[
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: section('Cerita Komunitas', 'Lihat semua cerita', 's06'),
        ),
        panel(
          Row(
            spacing: 10,
            children: [
              badgeIcon(
                Icons.forum_outlined,
                bg: peach,
                fg: const Color(0xff8b3e31),
                size: 38,
                radius: 12,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading(story.alias, 14),
                    Text(
                      story.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 17),
            ],
          ),
          pad: 12,
          color: const Color(0xfffff8f4),
          border: const Color(0xffffd3c2),
          tap: () => go('s09', story),
        ).explain(
          'Cerita Komunitas',
          'Ketuk cuplikan untuk membaca cerita lengkap. Beri dukungan atau tulis komentar dengan nama samaran.',
        ),
      ],
    ]);
  }

  Widget staffHome() {
    final teacher = user.role == 'p';
    final alert = demo.alerts.first;
    final grid = teacher
        ? [
            ('Daftar Konsultasi', 'p02', sky, Icons.forum_outlined, teal),
            (
              'Laporan Orang Tua',
              'p13a',
              cream,
              Icons.description_outlined,
              const Color(0xff90551e),
            ),
            ('Koordinasi', 'ko01', sky, Icons.hub, teal),
            (
              'Laporan ke Dinas',
              'p14a',
              lilac,
              Icons.description_outlined,
              const Color(0xff5b5199),
            ),
          ]
        : [
            ('Laporan Guru', 'di02', sky, Icons.description_outlined, teal),
            (
              'Moderasi Komunitas',
              'di04',
              peach,
              Icons.fact_check_outlined,
              const Color(0xffa43c24),
            ),
            (
              'Kelola Edukasi',
              'di06a',
              lilac,
              Icons.play_circle_outline,
              const Color(0xff5b5199),
            ),
            (
              'Notifikasi',
              'di07',
              cream,
              Icons.notifications_none,
              const Color(0xff90551e),
            ),
          ];
    return page('Beranda', [
      panel(
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 102),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      teacher ? 'Hai, ${user.name}!' : 'Beranda Dinas',
                      style: type(28, 700, navy),
                    ),
                    Text(
                      teacher
                          ? 'Guru BK · SMKN 1 Jombang'
                          : 'Koordinasi dan perlindungan anak',
                    ),
                  ],
                ),
              ),
              panel(
                Image.asset(
                  teacher ? 'assets/debby.png' : 'assets/logo-dinas-ppa.webp',
                  width: teacher ? 84 : 54,
                  height: teacher ? 84 : 54,
                ),
                radius: 25,
                pad: teacher ? 3 : 11,
                color: Colors.white70,
                border: white,
              ),
            ],
          ),
        ),
        pad: 20,
        gradient: skyGradient,
        border: null,
        radius: 28,
      ),
      if (teacher)
        panel(
          Row(
            spacing: 12,
            children: [
              Container(
                width: 6,
                height: 90,
                decoration: BoxDecoration(
                  color: red,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 5,
                  children: [
                    Row(
                      spacing: 5,
                      children: [
                        const Icon(
                          Icons.emergency_share_outlined,
                          color: red,
                          size: 18,
                        ),
                        Text(
                          'SOS baru (${demo.alerts.length})',
                          style: type(16, 650, red),
                        ),
                      ],
                    ),
                    mono('Dibuat · ${alert.time.split(" ").last}'),
                    action(
                      'Buka SOS',
                      () => go('p05'),
                      color: red,
                      height: 40,
                      radius: 24,
                    ),
                  ],
                ),
              ),
            ],
          ),
          color: blush,
          pad: 12,
          border: dangerLine,
        ).explain(
          'SOS baru',
          'Buka permintaan yang ditugaskan kepada Anda. Periksa waktu dan status sebelum menindaklanjuti.',
        )
      else
        panel(
          Row(
            spacing: 12,
            children: [
              badgeIcon(Icons.emergency_share_outlined, fg: white, bg: red),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SOS baru', style: type(16, 650, red)),
                    small(alert.time, red),
                    small('Buka pemberitahuan SOS', red),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: red),
            ],
          ),
          color: blush,
          pad: 12,
          border: dangerLine,
          tap: () => go('di08', alert),
        ).explain(
          'Pemberitahuan SOS',
          'Ketuk untuk membaca pemberitahuan dari sekolah. Dinas hanya melihat waktu dan status, tanpa identitas atau bukti siswa.',
        ),
      heading(teacher ? 'Tugas pendampingan' : 'Layanan Dinas'),
      for (final start in [0, 2])
        Row(
          spacing: 12,
          children: [
            for (final (name, target, bg, icon, fg) in grid.skip(start).take(2))
              service(
                name,
                target,
                bg,
                target == 'ko01'
                    ? Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white70,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: dinasOutlineIcon(25),
                      )
                    : badgeIcon(icon, bg: Colors.white70, fg: fg, size: 42),
                height: teacher ? 138 : 122,
              ),
          ],
        ),
      if (teacher)
        link(
          'Kelola Materi Edukasi',
          'p10a',
          Icons.play_circle_outline,
          'Video & kuis Siswa dan Orang Tua',
        ).explain(
          'Kelola Materi Edukasi',
          'Buat materi dan kuis, lalu pilih apakah pembacanya siswa atau orang tua.',
        )
      else
        link(
          'Koordinasi langsung',
          'ko01',
          Icons.hub_outlined,
          'Hubungi Guru BK',
        ).explain(
          'Koordinasi langsung',
          'Diskusikan langkah pendampingan dengan Guru BK. Jawaban untuk laporan resmi dicatat di Laporan Guru.',
        ),
    ]);
  }

  Widget familyHome() {
    final r = demo.familyReports.first;
    return page('Rumah REKAT', [
      panel(
        stackItems([
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/family.png',
              height: 146,
              fit: BoxFit.cover,
            ),
          ),
          heading('Mendampingi anak dimulai dari mendengarkan', 22),
          const Text(
            'Panduan keluarga & laporan resmi Guru BK — bukan pemantau percakapan anak.',
          ),
        ], 8),
        gradient: const LinearGradient(colors: [Color(0xfffff5e7), cream]),
        border: const Color(0xfff7d9b3),
        radius: 28,
      ).explain(
        'Rumah REKAT',
        'Di sini Anda bisa belajar mendampingi anak dan membaca laporan Guru BK. Percakapan pribadi anak tetap terpisah.',
        radius: 28,
      ),
      panel(
        Row(
          spacing: 10,
          children: [
            badgeIcon(Icons.description_outlined),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  tag('Baru'),
                  heading(r.title, 16),
                  small('Laporan resmi dari Bu Debby · Guru BK'),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 16),
          ],
        ),
        pad: 12,
        tap: () => go('pa06b', r),
      ).explain(
        'Laporan dari sekolah',
        'Ketuk kartu ini untuk membuka laporan terbaru tentang anak Anda.',
      ),
      panel(
        Row(
          spacing: 12,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/support.png',
                width: 112,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  small('Video pilihan', teal),
                  heading('Ketika anak mulai bercerita', 16),
                  mono('0:16 · 2 soal'),
                ],
              ),
            ),
          ],
        ),
        pad: 8,
        tap: () => go('pa03'),
      ).explain(
        'Video pilihan',
        'Buka contoh percakapan saat anak mulai bercerita. Coba kalimat yang terasa alami bagi keluarga Anda.',
      ),
      heading('Panduan keluarga'),
      Row(
        spacing: 12,
        children: [
          service(
            'Kenali perubahan anak',
            'pa02',
            lilac,
            badgeIcon(Icons.psychology_alt_outlined, bg: white),
          ),
          service(
            'Dukungan Keluarga',
            'pa04',
            peach,
            badgeIcon(Icons.family_restroom, bg: white),
          ),
        ],
      ),
      link(
        'Direktori Bantuan',
        'pa05',
        Icons.support,
        'Layanan konseling & perlindungan anak',
      ).explain(
        'Direktori Bantuan',
        'Temukan rujukan pendampingan dari sekolah untuk keluarga Anda.',
      ),
    ]);
  }
}

const _serviceTips = {
  's06':
      'Baca cerita teman atau tulis ceritamu dengan nama samaran. Dinas akan meninjaunya sebelum tayang.',
  's15a':
      'Pilih materi dari Guru BK atau Dinas, tonton video singkat, lalu coba kuisnya. Kamu boleh mengulang sepuasnya!',
  's08':
      'Buka draf atau lihat apakah ceritamu masih ditinjau, perlu diperbaiki, atau sudah tayang.',
  's17':
      'Lihat balasan Guru BK, kabar dari moderator, dan perubahan status SOS di satu tempat.',
  'p02':
      'Pilih siswa yang Anda dampingi untuk membaca dan membalas pesan pribadi.',
  'p13a':
      'Susun ringkasan perkembangan untuk wali yang terhubung. Jaga isi chat siswa tetap pribadi.',
  'ko01':
      'Buka percakapan kerja dengan Dinas. Gunakan ringkasan tanpa identitas siswa.',
  'p14a': 'Kirim laporan resmi dan pantau jawaban Dinas di sini.',
  'di02':
      'Buka ringkasan dari Guru BK. Filter laporan yang belum dijawab untuk menentukan prioritas.',
  'di04':
      'Periksa cerita dan laporan konten. Samarkan identitas sebelum menyetujui publikasi.',
  'di06a':
      'Siapkan materi dan kuis untuk siswa atau keluarga. Simpan sebagai draf sampai siap terbit.',
  'di07':
      'Lihat pemberitahuan SOS, antrean cerita, dan laporan yang memerlukan perhatian.',
  'pa02':
      'Kenali perubahan kebiasaan anak dan pelajari cara memulai obrolan tanpa menghakimi.',
  'pa04': 'Temukan langkah sederhana untuk mendampingi anak di rumah.',
};

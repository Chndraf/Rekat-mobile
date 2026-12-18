part of 'main.dart';

extension _StudentPages on _ScreenState {
  Widget student() {
    if (id == 's00location') {
      return page(
        'Izin lokasi',
        [],
        full: _LocationGate(
          onContinue: () {
            root(item is String ? item as String : 's02');
          },
        ),
      );
    }
    if (id.startsWith('s01')) {
      final i = ['s01a', 's01b', 's01c'].indexOf(id);
      final title = [
        'Mulai dari ceritamu',
        'Siapa yang membaca?',
        'Belajar lewat video',
      ][i];
      final text = [
        'Guru BK kamu sudah ditentukan sekolah. Kamu bisa mulai dengan satu kalimat.',
        'Pesanmu dibaca Guru BK. Cerita di Komunitas bisa dibaca siswa lain setelah ditinjau.',
        'Tonton materi, lalu coba kuisnya. Kamu bisa mengulang kapan saja.',
      ][i];
      void enter([String target = 's02']) {
        go('s00location', target, true);
      }

      return page(
        title,
        [],
        full: fitScreen(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (i < 2)
                Align(
                  alignment: Alignment.centerLeft,
                  child:
                      TextButton(
                        onPressed: enter,
                        child: const Text('Lewati'),
                      ).explain(
                        'Lewati pengenalan',
                        'Kalau sudah kenal REKAT, lewati pengenalan dan atur izin lokasi sebelum masuk ke beranda.',
                      ),
                )
              else
                const SizedBox(height: 48),
              const Spacer(),
              Center(
                child: Container(
                  width: 192,
                  height: 192,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        i == 0
                            ? const Color(0x00ffffff)
                            : i == 1
                            ? peach
                            : lilac,
                        Colors.white70,
                      ],
                    ),
                  ),
                  child: i == 0 ? wave(144) : mascot(i, 175),
                ).explain(title, text, radius: 28),
              ),
              const SizedBox(height: 16),
              Text(title, textAlign: TextAlign.center, style: type(24, 700)),
              const SizedBox(height: 8),
              Text(
                text,
                textAlign: TextAlign.center,
                style: type(14, 400, muted),
              ),
              const Spacer(),
              const SizedBox(height: 14),
              Row(
                spacing: 8,
                children: [
                  for (var j = 0; j < 3; j++)
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: j <= i ? blue : const Color(0xffd9e4eb),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              action(
                i == 2 ? 'Lanjut ke izin lokasi' : 'Lanjut',
                () => i == 2 ? enter() : go(i == 0 ? 's01b' : 's01c'),
                color: blue,
                radius: 30,
                arrow: i != 2,
              ).explain(
                i == 2 ? 'Lanjut ke izin lokasi' : 'Lanjut',
                i == 2
                    ? 'Atur izin lokasi terlebih dahulu, lalu mulai menjelajahi beranda bersama Reka.'
                    : 'Ketuk untuk membuka bagian berikutnya. Garis biru menunjukkan sejauh mana kamu sudah membaca.',
                radius: 26,
              ),
              if (i == 2) ...[
                const SizedBox(height: 12),
                action(
                  'Langsung cerita',
                  () => enter('s03'),
                  color: mist,
                  radius: 28,
                  height: 44,
                ).explain(
                  'Langsung cerita',
                  'Ingin mulai ngobrol sekarang? Atur izin lokasi, lalu temui Guru BK di Ruang Cerita.',
                  radius: 26,
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    }
    final feed = demo.stories.where((s) => s.status == 'Tayang');
    switch (id) {
      case 's02':
        return studentHome();
      case 's03':
        return page('Ruang Cerita', [
          panel(
            stackItems([
              Container(
                padding: const EdgeInsets.all(20),
                constraints: const BoxConstraints(minHeight: 110),
                decoration: const BoxDecoration(gradient: skyGradient),
                child: Row(
                  spacing: 12,
                  children: [
                    portrait('debby', 59),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        heading('Bu Debby', 24),
                        tag('Guru BK kamu', Colors.white70),
                      ],
                    ),
                  ],
                ),
              ).explain(
                'Guru BK kamu',
                'Bu Debby adalah pendamping yang ditetapkan sekolah. Pesanmu akan masuk ke percakapan dengannya.',
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: stackItems([
                  notice(
                    'Bu Debby melihat nama akunmu. Laporan untuk orang tua ditulis terpisah dari chat ini.',
                    color: mist,
                  ).explain(
                    'Privasi chat',
                    'Guru BK melihat nama akunmu. Wali hanya menerima laporan yang ditulis terpisah.',
                  ),
                  action(
                    'Mulai cerita',
                    () => go('s05'),
                    color: blue,
                    icon: Icons.chat_bubble_outline,
                  ).explain(
                    'Mulai cerita',
                    'Ketuk di sini untuk membuka chat. Kamu bisa mulai dengan kalimat sederhana seperti “Bu, boleh aku cerita?”',
                  ),
                  button(
                    'Siapa yang bisa membaca?',
                    () => go('s04'),
                    white,
                  ).explain(
                    'Siapa yang bisa membaca?',
                    'Kamu boleh cek dulu batas privasi dan kapan sekolah perlu berkoordinasi.',
                  ),
                ], 10),
              ),
            ], 0),
            pad: 0,
            shadow: true,
            radius: 28,
          ),
        ]);
      case 's04':
        return page('Siapa yang bisa membaca?', [
          info(
            'Pesan privat (Ruang Cerita)',
            'Bu Debby melihat nama akunmu. Percakapan ini hanya antara kamu dan Bu Debby, tidak otomatis dikirim ke orang tua atau Dinas.',
            sky,
          ).explain(
            'Pesan privat',
            'Baca siapa yang bisa melihat pesan dan nama akunmu di Ruang Cerita.',
          ),
          info(
            'Laporan untuk orang tua',
            'Laporan orang tua ditulis terpisah oleh Guru BK. Isi chat dan cerita Komunitas tidak pernah disalin otomatis ke laporan tersebut.',
            paper,
          ).explain(
            'Laporan untuk orang tua',
            'Wali mendapat ringkasan yang ditulis Guru BK secara terpisah. Chat pribadimu tidak otomatis disalin.',
          ),
          info(
            'Batas kerahasiaan & koordinasi',
            'Jika ada risiko keselamatan serius, Guru BK dapat berkoordinasi dengan Dinas di ruang terpisah sesuai prosedur sekolah. Dinas tidak masuk ke chat ini.',
            const Color(0xfff8f2ed),
          ).explain(
            'Koordinasi',
            'Jika ada risiko keselamatan, Guru BK dapat berdiskusi di ruang terpisah. Dinas tidak masuk ke chat ini.',
          ),
          action(
            'Mulai cerita',
            () => go('s05'),
            color: blue,
            radius: 26,
          ).explain(
            'Siap bercerita?',
            'Ketuk di sini untuk menulis pesan pertama kepada Bu Debby.',
          ),
        ], inset: 24);
      case 's06':
        return page(
          'Komunitas',
          [
            for (final s in feed) storyCard(s),
            if (feed.isEmpty) small('Belum ada cerita yang tayang.'),
          ],
          floating:
              action(
                'Bagikan cerita',
                () => go('s07'),
                color: coral,
                radius: 30,
                icon: Icons.edit_note,
              ).explain(
                'Bagikan cerita',
                'Mau berbagi pengalaman? Tulis dengan nama samaran, lalu kirim ke Dinas untuk ditinjau sebelum tayang.',
                radius: 25,
              ),
        );
      case 's07':
        return page('Bagikan cerita', [
          Align(
            alignment: Alignment.centerLeft,
            child: tag('☺  Sebagai ${user.alias}').explain(
              'Nama samaran',
              'Nama ini yang akan terlihat oleh teman saat ceritamu tayang. Kamu bisa mengubahnya di profil.',
            ),
          ),
          field(
            'Cerita',
            caption: 'Cerita (teks saja)',
            hint: 'Tulis ceritamu atau pesan semangat untuk teman-teman...',
            lines: 7,
            initial: demo.drafts[user.id] ?? '',
            limit: 600,
          ),
          small('Jangan tulis nama, kelas, sekolah, atau kontak pribadi.'),
          button('Kirim untuk ditinjau Dinas', () {
            if (!valid(['Cerita'])) return;
            demo.stories.insert(0, Story(user.id, user.alias, value('Cerita')));
            demo.drafts.remove(user.id);
            inputs['Cerita']!.clear();
            go('s08');
          }).explain(
            'Kirim untuk ditinjau',
            'Setelah kamu kirim, Dinas akan memeriksa ceritamu. Cek perkembangan dan catatan perbaikan di Ceritaku.',
          ),
          TextButton(
            onPressed: () {
              demo.drafts[user.id] = value('Cerita');
              back();
            },
            child: const Text('Simpan draf'),
          ).explain(
            'Simpan draf',
            'Belum siap berbagi? Simpan dulu, lalu lanjutkan dari Ceritaku selama sesi ini.',
          ),
        ]);
      case 's08':
        return page('Ceritaku', [
          link(
            demo.drafts.containsKey(user.id)
                ? 'Lanjut menulis'
                : 'Tulis cerita',
            's07',
            Icons.edit,
            demo.drafts[user.id] ?? '',
          ).explain(
            demo.drafts.containsKey(user.id)
                ? 'Lanjut menulis'
                : 'Tulis cerita',
            demo.drafts.containsKey(user.id)
                ? 'Buka kembali tulisan yang belum selesai. Draf belum dikirim ke moderator.'
                : 'Mulai tulisan baru di sini. Setelah dikirim, statusnya akan muncul di bawah.',
          ),
          for (final s in demo.stories.where((s) => s.author == user.id))
            info(s.status, '${s.body}\n${s.reason}').explain(
              'Status cerita',
              'Periksa status dan catatan moderator. Jika perlu perbaikan, baca alasannya sebelum menulis kembali.',
            ),
        ]);
      case 's09':
        final s = item as Story;
        return page('Detail cerita', [
          storyCard(s, detail: true),
          heading('Dukungan teman').explain(
            'Dukungan teman',
            'Baca tanggapan dari teman di bawah cerita. Gunakan kata-kata yang membuat penulis merasa didengar.',
          ),
          for (final c in s.comments) info('Komentar', c),
          next('Tulis komentar', 's10', s).explain(
            'Tulis komentar',
            'Berikan dukungan kepada penulis dengan nama samaranmu.',
          ),
          link(
            'Laporkan konten',
            's10b',
            Icons.flag_outlined,
            '',
            Colors.white,
            s,
          ),
        ]);
      case 's10':
      case 's10b':
        final s = item as Story;
        final report = id == 's10b';
        final label = report ? 'Alasan laporan' : 'Komentar';
        return page(report ? 'Laporkan konten' : 'Tulis komentar', [
          info(s.alias, s.body).explain(
            'Cerita yang dipilih',
            'Periksa lagi tulisan yang ingin kamu tanggapi agar tidak salah cerita.',
          ),
          field(label, lines: 4, limit: 300),
          button('Kirim', () {
            if (!valid([label])) return;
            if (report) {
              s.reason = value(label);
              s.status = 'Dilaporkan';
              back();
            } else {
              s.comments.add('${user.alias} · ${value(label)}');
            }
            back();
          }).explain(
            report ? 'Kirim laporan' : 'Kirim komentar',
            report
                ? 'Dinas akan memeriksa cerita ini di antrean moderasi.'
                : 'Ketuk untuk menambahkan dukunganmu ke kolom komentar cerita.',
          ),
        ]);
      case 's17':
        return page('Notifikasi', [
          for (final (title, description, icon, color, target, date) in [
            (
              'Balasan baru di Ruang Cerita',
              'Bu Debby membalas pesanmu. Ketuk untuk membuka.',
              Icons.chat_bubble_outline,
              sky,
              's05',
              '10:14 WIB',
            ),
            (
              'Status cerita diperbarui',
              'Periksa status ceritamu di Ceritaku.',
              Icons.article_outlined,
              peach,
              's08',
              '18 Des 2026',
            ),
            (
              'Status SOS',
              'Pembaruan status tersedia di Riwayat SOS.',
              Icons.emergency_share_outlined,
              blush,
              's12a',
              'Kemarin',
            ),
          ])
            panel(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  badgeIcon(
                    icon,
                    bg: color,
                    radius: 24,
                    size: 40,
                    fg: color == blush ? red : teal,
                  ),
                  Expanded(
                    child: stackItems([
                      heading(title, 16),
                      small(description),
                      mono(date),
                    ], 3),
                  ),
                ],
              ),
              tap: () => go(target),
              pad: 12,
            ).explain(title, switch (target) {
              's05' =>
                'Ketuk untuk membuka chat Bu Debby dan membaca balasannya.',
              's08' =>
                'Buka Ceritaku untuk melihat hasil peninjauan moderator.',
              _ => 'Lihat perkembangan permintaan bantuan di Riwayat SOS.',
            }),
        ], gap: 8);
      default:
        return sos();
    }
  }

  Widget storyCard(Story s, {bool detail = false}) {
    final second = s.alias == 'Bintang Pagi';
    final liked = s.supporters.contains(user.id);
    final likes =
        (second
            ? 41
            : s.alias == 'Langit Senja'
            ? 24
            : 0) +
        s.supporters.length;
    Widget reaction(
      String title,
      IconData icon,
      Color bg,
      VoidCallback tap, {
      Color? border,
      Color color = navy,
    }) => panel(
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          Icon(icon, size: 15, color: color),
          Text(title, style: type(12, 650, color)),
        ],
      ),
      color: bg,
      tap: tap,
      border: border,
      pad: 8,
      radius: 22,
    );
    return panel(
      stackItems([
        Row(
          spacing: 8,
          children: [
            badgeIcon(
              second ? Icons.eco_outlined : Icons.face,
              bg: second ? cream : sky,
              size: 36,
              radius: 20,
            ),
            Expanded(child: heading(s.alias, 16)),
            small(
              second
                  ? 'Kemarin'
                  : s.author.isEmpty
                  ? '3 jam lalu'
                  : 'Baru',
            ),
          ],
        ),
        Text(s.body, style: type(detail ? 16 : 14)).explain(
          detail ? 'Cerita teman' : 'Baca cerita',
          detail
              ? 'Luangkan waktu membaca sampai selesai sebelum kamu menanggapi.'
              : 'Ketuk kartu cerita untuk membaca lanjutannya dan melihat dukungan dari teman.',
          radius: 8,
        ),
        if (detail) const Divider(),
        Wrap(
          spacing: 4,
          runSpacing: 5,
          children: [
            reaction(
              'Dukung ($likes)',
              Icons.favorite,
              liked ? coral : const Color(0xffffece9),
              () {
                if (liked) {
                  s.supporters.remove(user.id);
                } else {
                  s.supporters.add(user.id);
                }
                refresh();
              },
              color: const Color(0xff68001a),
            ).explain(
              'Dukung',
              'Ketuk hati untuk menyemangati penulis. Ketuk sekali lagi untuk membatalkan dukungan.',
              radius: 22,
            ),
            if (!detail)
              reaction(
                'Komentar',
                Icons.chat_bubble_outline,
                white,
                () => go('s09', s),
                border: line,
              ).explain(
                'Komentar',
                'Buka tanggapan teman dan tulis komentar positif untuk penulis.',
                radius: 22,
              ),
            reaction(
              'Laporkan',
              Icons.flag_outlined,
              white,
              () => go('s10b', s),
              color: muted,
            ).explain(
              'Laporkan',
              'Jika ada konten yang mengganggu, gunakan tombol ini untuk menjelaskan alasannya ke moderator.',
              radius: 22,
            ),
          ],
        ),
      ]),
      shadow: true,
      pad: detail ? 24 : 16,
      tap: detail ? null : () => go('s09', s),
    );
  }

  String alertId(Alert a) =>
      'SOS-2026-0${841 + demo.alerts.length - demo.alerts.indexOf(a)}';
  Widget alertTile(Alert a) {
    final student = user.role == 's';
    return panel(
      stackItems([
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [mono(alertId(a)), tag(a.status)],
        ),
        small(a.time),
        const Divider(),
        Row(
          children: [
            const Icon(Icons.location_off_outlined, size: 16, color: muted),
            const SizedBox(width: 6),
            Expanded(child: small('Lokasi tidak tersedia')),
            if (a.evidence.isNotEmpty) small('1 bukti'),
            const Icon(Icons.chevron_right, size: 16),
          ],
        ),
      ], 8),
      border: student ? line : dangerLine,
      tap: () => go(student ? 's12b' : 'p06', a),
    ).explain(
      student ? 'Riwayat permintaan' : 'Permintaan yang ditugaskan',
      student
          ? 'Buka kartu untuk melihat status dan bukti yang kamu lampirkan.'
          : 'Buka nomor SOS untuk memeriksa permintaan siswa dan memperbarui statusnya.',
    );
  }

  Widget sos() {
    if (id == 's14') {
      final (alert, name) = item as (Alert, String);
      return page('Pratinjau bukti', [
        Image.asset(
          'assets/evidence.png',
          height: 192,
          fit: BoxFit.cover,
        ).explain(
          'Pratinjau',
          'Periksa pratinjau ini sebelum melampirkannya ke permintaan bantuan.',
        ),
        Text('$name · bukti_koridor.jpg'),
        button('Lampirkan bukti', () {
          alert.evidence = '$name · bukti_koridor.jpg';
          root('s12a');
        }).explain(
          'Lampirkan bukti',
          'Lampiran akan ditautkan ke nomor SOS ini. Pastikan tidak ada informasi yang tidak perlu dibagikan.',
        ),
        TextButton(onPressed: back, child: const Text('Ganti file')).explain(
          'Ganti file',
          'Pilih foto atau berkas lain sebelum melampirkannya.',
        ),
      ]);
    }
    if (id == 's12a') {
      return page('Riwayat SOS', [
        if (!demo.alerts.any((a) => a.student == user.id))
          info(
            'Belum ada riwayat',
            'Permintaan bantuanmu akan muncul di sini.',
          ).explain(
            'Riwayat SOS',
            'Belum ada permintaan bantuan. Setelah kamu membuat permintaan, riwayatnya akan muncul di sini.',
          ),
        for (final a in demo.alerts.where((a) => a.student == user.id))
          alertTile(a),
      ]);
    }
    final a = item as Alert;
    const warning =
        'Pengiriman ke layanan bantuan belum tersedia. Jika membutuhkan bantuan segera, hubungi Guru BK atau orang dewasa tepercaya secara langsung.';
    switch (id) {
      case 's11':
        return page('Permintaan bantuan', [
          const SizedBox(height: 38),
          const Center(
            child: CircleAvatar(
              backgroundColor: sky,
              radius: 62,
              child: CircleAvatar(
                backgroundColor: white,
                radius: 52,
                child: Icon(
                  Icons.emergency_share_outlined,
                  size: 44,
                  color: teal,
                ),
              ),
            ),
          ),
          Center(child: heading('Permintaan bantuan', 24)),
          Center(child: mono('${alertId(a)} · ${a.time}')),
          box([
            heading('Lokasi tidak dilampirkan', 14),
            small(warning),
          ]).explain(
            'Permintaan bantuan',
            'Nomor di atas menandai permintaanmu. Periksa status pengiriman dan perkembangan penanganannya di bawah.',
          ),
          action(
            'Lihat status SOS',
            () => go('s12b', a),
            color: blue,
            radius: 25,
          ).explain(
            'Lihat status SOS',
            'Buka linimasa untuk melihat pembaruan status dari Guru BK.',
          ),
          if (!a.mistake) ...[
            action(
              'Tambahkan bukti jika aman',
              () => go('s13', a),
              color: cream,
              icon: Icons.photo_camera_outlined,
              radius: 25,
            ).explain(
              'Bukti opsional',
              'Lampirkan bukti hanya jika aman. Kamu boleh melewati langkah ini.',
            ),
            TextButton(
              onPressed: () {
                a.mistake = true;
                refresh();
              },
              child: Text('Saya salah tekan', style: type(13, 650, red)),
            ).explain(
              'Salah tekan?',
              'Ketuk untuk menandai permintaan ini sebagai salah tekan. Riwayatnya tetap ada.',
            ),
          ] else
            const Center(child: Text('Ditandai salah tekan')),
        ], inset: 24);
      case 's12b':
        return page('Status Permintaan SOS', [
          box([
            heading('Linimasa Status'),
            for (final text in [
              'Dibuat di perangkat · ${a.time}',
              a.status,
              if (a.mistake) 'Ditandai salah tekan',
            ])
              Row(
                spacing: 10,
                children: [
                  const Icon(Icons.radio_button_checked, size: 18, color: teal),
                  Expanded(child: Text(text)),
                ],
              ),
          ]).explain(
            'Linimasa',
            'Lihat waktu pembuatan dan status terbaru dari Guru BK.',
          ),
          info('Lokasi Perangkat', warning, sky).explain(
            'Lokasi perangkat',
            'Periksa apakah lokasi perangkat dilampirkan ke permintaan ini.',
          ),
          box([
            heading('Bukti REKAT (Opsional)'),
            small(a.evidence.isEmpty ? 'Belum ada' : a.evidence),
            if (!a.mistake)
              action(
                'Tambahkan Bukti Jika Aman',
                () => go('s13', a),
                color: cream,
                icon: Icons.add_a_photo_outlined,
              ),
          ]).explain(
            'Bukti REKAT',
            'Periksa lampiran untuk nomor SOS ini. Jika aman, kamu bisa menambahkan bukti.',
          ),
          button('Kembali ke beranda', () => root('s02')).explain(
            'Kembali ke beranda',
            'Status ini bisa kamu buka lagi melalui Profil dan Riwayat SOS.',
          ),
        ]);
      case 's13':
        return page('Tambahkan Bukti', [
          panel(
            Image.asset('assets/evidence.png', height: 176, fit: BoxFit.cover),
            pad: 12,
            color: mist,
            radius: 28,
          ),
          notice(
            'Peringatan keselamatan. Dokumentasikan hanya jika situasi aman. Jangan mendekati situasi berisiko untuk mengambil bukti.',
            icon: Icons.health_and_safety_outlined,
            color: peach,
          ).explain(
            'Utamakan keselamatan',
            'Bukti tidak wajib. Tidak perlu mendekati situasi berisiko untuk mengambil foto.',
          ),
          link(
            'Ambil Foto / Video',
            's13b',
            Icons.photo_camera_outlined,
            'Ambil gambar jika situasi aman',
            blue,
            a,
          ).explain(
            'Ambil foto atau video',
            'Buka pilihan kamera untuk menambahkan foto atau video. Utamakan keselamatanmu.',
          ),
          link(
            'Unggah File',
            's13b',
            Icons.upload_file,
            'Pilih foto atau video yang sudah ada',
            white,
            a,
          ).explain(
            'Unggah file',
            'Pilih berkas lalu periksa pratinjaunya sebelum melampirkan.',
          ),
          const SizedBox(height: 16),
          action(
            'Lewati (Bukti Bersifat Opsional)',
            back,
            color: mist,
            radius: 24,
          ).explain(
            'Lewati bukti',
            'Jika tidak punya bukti atau belum aman, kembali tanpa melampirkan apa pun.',
          ),
        ], inset: 24);
      case 's13b':
        return page('Pemilihan media', [
          for (final name in ['Kamera', 'Berkas'])
            tile(
              name,
              'Foto · JPG',
              Icons.photo_camera_outlined,
              () => go('s14', (a, name)),
            ).explain(
              name,
              name.startsWith('Kamera')
                  ? 'Gunakan kamera ketika situasi sudah aman.'
                  : 'Periksa file sebelum ditambahkan ke permintaan bantuan.',
            ),
        ]);
      default:
        throw StateError(id);
    }
  }
}

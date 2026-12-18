part of 'main.dart';

extension _StaffPages on _ScreenState {
  Widget chat() {
    final coordination = id == 'ko01';
    final teacher = user.role == 'p';
    final student = teacher && !coordination ? item as Account : user;
    final key = coordination ? '@coordination' : student.id;
    final messages = demo.messages.putIfAbsent(key, () => []);
    final controller = inputs.putIfAbsent('Pesan', TextEditingController.new);
    void send() {
      if (!valid(['Pesan'])) return;
      messages.add((user.id, value('Pesan')));
      controller.clear();
      refresh();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
      });
    }

    final recipient = coordination
        ? teacher
              ? 'Dinas'
              : 'Bu Debby'
        : teacher
        ? student.name
        : 'Bu Debby';
    final label = coordination
        ? 'Koordinasi'
        : teacher
        ? 'Siswa ditugaskan · Ruang Cerita'
        : 'Guru BK kamu';
    return page(
      recipient,
      [
        if (coordination)
          notice(
            'Gunakan ringkasan yang diperlukan tanpa menyertakan identitas siswa.',
            icon: Icons.hub_outlined,
          ).explain(
            'Koordinasi',
            'Ruang ini menghubungkan Guru BK dan Dinas. Gunakan ringkasan tanpa identitas siswa. Buat laporan resmi di menu Laporan.',
          )
        else
          Center(
            child:
                panel(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      const Icon(Icons.lock_outline, size: 14, color: teal),
                      small('Hari ini · Percakapan privat'),
                    ],
                  ),
                  pad: 5,
                  radius: 18,
                ).explain(
                  'Percakapan privat',
                  teacher
                      ? 'Hanya Anda dan siswa yang ditugaskan yang bisa membaca percakapan ini.'
                      : 'Di sini hanya kamu dan Bu Debby yang bisa membaca pesan. Kamu boleh bercerita sedikit demi sedikit.',
                ),
          ),
        for (final (i, m) in messages.indexed) bubble(m, i),
        if (!teacher && !coordination)
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final hint in [
                'Aku ingin didengar dulu',
                'Aku butuh saran',
                'Boleh minta waktu bertemu?',
              ])
                panel(
                  Text(hint, style: type(12, 500, navy)),
                  tap: () {
                    controller.text = hint;
                  },
                  pad: 11,
                  radius: 13,
                ),
            ],
          ).explain(
            'Pembuka obrolan',
            'Belum tahu harus mulai dari mana? Ketuk salah satu kalimat untuk mengisinya ke kolom pesan. Kamu masih bisa mengeditnya.',
          ),
      ],
      header: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: const BoxDecoration(
          color: Color(0xfff4f9fc),
          border: Border(bottom: BorderSide(color: line)),
        ),
        child: Row(
          spacing: 7,
          children: [
            backButton(),
            if (!teacher || coordination)
              portrait('debby', 40, agency: coordination && teacher),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [heading(recipient, 16), small(label)],
              ),
            ),
            if (teacher && !coordination)
              InkWell(
                onTap: () => go('p04a', student),
                child: tag('Catatan', cream),
              ).explain(
                'Catatan internal',
                'Tulis catatan pendampingan untuk siswa ini. Catatan tidak muncul di chat atau laporan wali.',
                last: true,
              ),
            if (id == 's05')
              IconButton(
                onPressed: () => go('s04'),
                icon: const Icon(Icons.info_outline, color: teal),
              ).explain(
                'Privasi chat',
                'Ketuk ikon ini untuk melihat siapa yang bisa membaca cerita atau menerima laporan.',
                last: true,
                radius: 22,
              ),
            help(),
          ],
        ),
      ),
      footer: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: white,
          border: Border(top: BorderSide(color: line)),
        ),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child:
                  TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    style: type(14),
                    decoration: InputDecoration(
                      hintText: coordination
                          ? 'Pesan koordinasi'
                          : teacher
                          ? 'Tulis balasan ke siswa...'
                          : 'Tulis ceritamu...',
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: line),
                      ),
                      fillColor: const Color(0xfff4f9fc),
                      isDense: true,
                    ),
                  ).explain(
                    'Tulis pesan',
                    coordination
                        ? 'Tulis pertanyaan atau langkah yang perlu dikoordinasikan dengan rekan kerja.'
                        : teacher
                        ? 'Tulis balasan untuk siswa yang namanya tertera di atas.'
                        : 'Tulis apa yang ingin kamu ceritakan. Periksa lagi pesannya sebelum dikirim.',
                    radius: 24,
                  ),
            ),
            if (id == 's05')
              IconButton.filled(
                onPressed: send,
                tooltip: 'Kirim',
                style: IconButton.styleFrom(
                  backgroundColor: blue,
                  foregroundColor: navy,
                  minimumSize: const Size.square(44),
                ),
                icon: const Icon(Icons.send_outlined, size: 20),
              ).explain(
                'Kirim pesan',
                'Ketuk panah untuk menambahkan pesan ke percakapan dengan Bu Debby.',
                radius: 22,
              )
            else
              action(
                coordination ? 'Kirim' : 'Kirim ke siswa',
                send,
                color: blue,
                height: 44,
              ).explain(
                'Kirim pesan',
                coordination
                    ? 'Gunakan percakapan kerja untuk menyelaraskan langkah bersama Guru BK atau Dinas.'
                    : 'Kirim balasan ke ruang percakapan siswa yang sedang Anda dampingi.',
              ),
          ],
        ),
      ),
      floating:
          id == 's05' &&
              messages.length <= 2 &&
              MediaQuery.viewInsetsOf(context).bottom == 0
          ? IgnorePointer(child: mascot(3, 100))
          : null,
    );
  }

  Widget bubble((String, String) m, int i) {
    final mine = m.$1 == user.id;
    final name = demo.accounts.firstWhere((a) => a.id == m.$1).name;
    final time = m.$1 == 'putri' && i == 0
        ? '10:12'
        : m.$1 == 'guru' && i == 1
        ? '10:14'
        : 'Sekarang';
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: .82,
        child: Column(
          crossAxisAlignment: mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: mine ? sky : white,
                border: Border.all(color: line),
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomRight: Radius.circular(mine ? 8 : 20),
                  bottomLeft: Radius.circular(mine ? 20 : 8),
                ),
              ),
              child: Text(m.$2),
            ),
            mono('$time · ${mine ? "Terkirim" : name}'),
          ],
        ),
      ),
    );
  }

  Widget staff() {
    final teacher = user.role == 'p';
    final family = user.role == 'pa';
    final coordination =
        link(
          'Koordinasi',
          'ko01',
          Icons.forum_outlined,
          teacher ? 'Dengan Dinas' : 'Dengan Guru BK',
          sky,
        ).explain(
          'Koordinasi',
          'Diskusikan tindak lanjut dengan Guru BK tanpa membagikan identitas siswa.',
        );
    final reports =
        link(
          teacher ? 'Laporan ke Dinas' : 'Laporan masuk',
          teacher ? 'p14a' : 'di02',
          Icons.description_outlined,
          '${demo.reports.where((r) => r.reply.isEmpty).length} menunggu jawaban',
        ).explain(
          'Laporan resmi',
          'Buka daftar laporan dan periksa mana yang masih menunggu tanggapan Dinas.',
        );
    final moderation =
        link(
          'Antrean moderasi',
          'di04',
          Icons.shield_outlined,
          '${demo.stories.where((s) => ['Ditinjau', 'Dilaporkan'].contains(s.status)).length} perlu ditinjau',
          cream,
        ).explain(
          'Antrean moderasi',
          'Tinjau cerita baru dan konten yang dilaporkan sebelum mengambil keputusan.',
        );
    final chats =
        link(
          'Konsultasi',
          'p02',
          Icons.chat_outlined,
          'Ruang Cerita siswa',
        ).explain(
          'Konsultasi',
          'Buka daftar siswa yang ditugaskan dan tanggapi pesan terbaru.',
        );
    final alerts =
        link(
          'Permintaan SOS',
          'p05',
          Icons.sos,
          '${demo.alerts.length} permintaan',
          cream,
        ).explain(
          'Permintaan SOS',
          'Periksa permintaan bantuan dari siswa yang Anda dampingi.',
        );
    final notices = [
      for (final a in demo.alerts)
        link('Pemberitahuan SOS', 'di08', Icons.sos, a.time, cream, a).explain(
          'Pemberitahuan SOS',
          'Buka pemberitahuan untuk melihat waktu dan status permintaan dari sekolah.',
        ),
    ];
    switch (id) {
      case 'p01':
      case 'di01':
        return staffHome();
      case 'p12':
      case 'di07':
        return page('Notifikasi', [
          if (teacher) ...[alerts, chats] else ...[...notices, moderation],
          reports,
        ]);
      case 'p02':
        return page(
          'Daftar Konsultasi',
          [
            for (final a in demo.accounts.reversed.where((a) => a.role == 's'))
              panel(
                Row(
                  spacing: 12,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: a.id == 'putri' ? cream : sky,
                      child: heading(a.name[0], 16),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          heading(a.name, 16),
                          small(
                            a.id == 'putri' ||
                                    demo.messages[a.id]?.lastOrNull?.$1 == a.id
                                ? 'Pesan baru belum dibaca'
                                : 'Aktif · Dibalas',
                          ),
                        ],
                      ),
                    ),
                    mono(a.id == 'putri' ? '10:14' : 'Kemarin'),
                  ],
                ),
                tap: () => go('p03', a),
                shadow: true,
              ).explain(
                'Daftar siswa',
                'Ketuk nama siswa untuk membuka chat. Baris di bawah nama memberi tahu jika ada pesan baru.',
              ),
          ],
          trailing: MediaQuery.sizeOf(context).width > 415
              ? tag('Bu Debby')
              : null,
        );
      case 'p04a':
      case 'p04b':
      case 'p04c':
        final a = item as Account;
        final notes = demo.notes.putIfAbsent(a.id, () => []);
        if (id == 'p04b') {
          return page('Buat catatan internal', [
            heading(a.name),
            field('Catatan', lines: 6),
            button('Simpan', () {
              if (valid(['Catatan'])) {
                notes.add(value('Catatan'));
                back();
              }
            }).explain(
              'Simpan catatan',
              'Tambahkan catatan ke riwayat internal siswa ini. Catatan tidak ditampilkan kepada siswa atau wali.',
            ),
          ]);
        }
        if (id == 'p04c') {
          return page('Ringkasan supervisi', [
            info(
              a.name,
              notes.isEmpty ? 'Belum ada catatan.' : notes.join('\n\n'),
            ).explain(
              'Ringkasan supervisi',
              'Baca kembali semua catatan pendampingan siswa ini. Isinya tidak diteruskan ke wali atau Dinas.',
            ),
          ]);
        }
        return page('Catatan internal', [
          heading(a.name),
          next('Buat catatan', 'p04b', a).explain(
            'Buat catatan',
            'Tambahkan informasi pendampingan yang hanya bisa dibaca Guru BK.',
          ),
          next('Ringkasan supervisi', 'p04c', a).explain(
            'Ringkasan supervisi',
            'Lihat seluruh catatan siswa ini dalam satu ringkasan.',
          ),
          for (final n in notes)
            info('Internal', n).explain(
              'Riwayat catatan',
              'Setiap entri di sini berasal dari catatan yang Anda simpan untuk siswa yang dipilih.',
            ),
        ]);
      case 'p05':
        return page(
          'Permintaan SOS',
          [
            if (filter == 0)
              for (final a in demo.alerts) alertTile(a)
            else if (filter == 1)
              info(
                'Belum ada permintaan',
                'Tidak ada permintaan yang ditugaskan.',
              )
            else
              info('Gagal memuat permintaan', 'Permintaan tidak dapat dimuat.'),
          ],
          lower: stackItems([
            small('Menampilkan hanya permintaan SOS sesuai penugasan Anda.'),
            filters(['Ditugaskan', 'Kosong', 'Error']),
          ]),
        );
      case 'p06':
      case 'di08':
      case 'p07':
        final a = item as Alert;
        if (id == 'p07') {
          return page('Bukti privat', [
            if (a.evidence.isNotEmpty)
              Image.asset(
                'assets/evidence.png',
                height: 224,
                fit: BoxFit.cover,
              ),
            info(
              'Lampiran bukti',
              a.evidence.isEmpty ? 'Belum ada lampiran' : a.evidence,
            ).explain(
              'Lampiran bukti',
              'Periksa nama file dan pratinjau bukti yang dilampirkan siswa. Jaga kerahasiaannya.',
            ),
          ]);
        }
        return page('Detail SOS', [
          info(
            teacher
                ? '1. Informasi Permintaan · ${demo.accounts.firstWhere((u) => u.id == a.student).name}'
                : 'SMKN 1 Jombang',
            '${a.time}\n${a.status}${a.mistake ? " · Salah tekan" : ""}',
          ).explain(
            'Informasi SOS',
            teacher
                ? 'Cocokkan nama pemohon, waktu, dan status. Perhatikan jika permintaan ditandai salah tekan.'
                : 'Periksa asal sekolah, waktu, dan status permintaan. Akses Dinas tidak mencakup identitas atau lampiran pribadi siswa.',
          ),
          if (teacher) ...[
            box([
              heading('2. Status'),
              tag(a.status),
              if (a.status != 'Selesai')
                button(
                  switch (a.status) {
                    'Menunggu konfirmasi' => 'Konfirmasi penerimaan',
                    'Ditinjau Guru BK' => 'Koordinasikan',
                    _ => 'Selesaikan',
                  },
                  () {
                    a.status = switch (a.status) {
                      'Menunggu konfirmasi' => 'Ditinjau Guru BK',
                      'Ditinjau Guru BK' => 'Dikoordinasikan',
                      _ => 'Selesai',
                    };
                    refresh();
                  },
                  blue,
                ),
            ]).explain(
              'Perbarui status',
              'Konfirmasi penerimaan, lanjutkan koordinasi, lalu tandai selesai. Setiap perubahan terlihat di riwayat siswa.',
            ),
            info('3. Lokasi perangkat', 'Lokasi belum dilampirkan.').explain(
              'Lokasi',
              'Periksa apakah lokasi tersedia dan perhatikan keterangannya sebelum menindaklanjuti.',
            ),
            box([
              heading('4. Bukti Terlampir'),
              link(
                'Bukti privat',
                'p07',
                Icons.image_outlined,
                a.evidence.isEmpty ? 'Belum ada lampiran' : a.evidence,
                white,
                a,
              ).explain(
                'Bukti privat',
                'Lihat bukti yang terhubung ke permintaan ini jika siswa menambahkannya.',
              ),
            ]),
          ] else
            coordination,
        ]);
      case 'di04':
        final buckets = [
          demo.stories.where((s) => s.status == 'Ditinjau'),
          demo.stories.where((s) => s.status == 'Dilaporkan'),
          demo.stories.where(
            (s) => s.status != 'Ditinjau' && s.status != 'Dilaporkan',
          ),
        ];
        return page(
          'Moderasi Komunitas',
          [
            if (buckets[filter].isEmpty)
              small('Belum ada cerita pada kategori ini.'),
            for (final s in buckets[filter])
              box([
                Row(
                  children: [
                    tag(s.status, peach),
                    const Spacer(),
                    small(s.author.isEmpty ? '18 Des 2026' : 'Baru'),
                  ],
                ),
                heading(s.alias, 18),
                Text(s.body),
                button('Tinjau cerita', () => go('di04b', s), white),
              ], tap: () => go('di04b', s)).explain(
                'Tinjau cerita',
                'Buka kartu untuk membaca cerita, melihat laporan, dan menentukan tindakan moderasi.',
              ),
          ],
          lower: stackItems([
            small('Hanya moderator Dinas yang dapat meninjau cerita.'),
            filters([
              for (final (i, title) in [
                'Menunggu',
                'Dilaporkan',
                'Ditinjau',
              ].indexed)
                '$title (${buckets[i].length})',
            ]),
          ]),
        );
      case 'di04b':
      case 'di04c':
      case 'di04d':
      case 'di04e':
        final s = item as Story;
        if (id == 'di04b') {
          return page('Tinjau cerita', [
            box([
              Align(
                alignment: Alignment.centerLeft,
                child: tag(s.status, peach),
              ),
              heading('${s.alias} (nama samaran)', 18),
              Text(s.body),
              if (s.reason.isNotEmpty) small(s.reason),
            ]).explain(
              'Cerita dan status',
              'Baca teks beserta catatan yang tersedia. Pastikan nama samaran dan isi tidak mengungkap identitas.',
            ),
            notice(
              'Periksa dan samarkan informasi pengenal sebelum menerbitkan. Identitas akun, chat, dan data SOS tidak tersedia di sini.',
              icon: Icons.shield_outlined,
            ),
            if (s.status != 'Tayang') ...[
              box([
                CheckboxListTile(
                  value: flag,
                  onChanged: (v) {
                    flag = v ?? false;
                    refresh();
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Saya sudah memeriksa bahwa cerita aman dan tidak memuat informasi pengenal.',
                    style: type(13, 650),
                  ),
                ).explain(
                  'Pemeriksaan privasi',
                  'Centang hanya sesudah memastikan cerita aman dan bebas dari informasi pengenal.',
                ),
                button('Setujui tayang', () {
                  if (!flag) {
                    toast('Periksa keamanan cerita lebih dulu.');
                    return;
                  }
                  s.status = 'Tayang';
                  s.reason = '';
                  back();
                }, blue).explain(
                  'Setujui tayang',
                  'Jika pemeriksaan selesai, terbitkan cerita agar muncul di Komunitas siswa.',
                ),
              ]),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child:
                        button('Samarkan informasi', () async {
                          await go('di04c', s);
                          if (mounted) {
                            flag = false;
                            refresh();
                          }
                        }, white).explain(
                          'Samarkan informasi',
                          'Ganti petunjuk identitas sebelum menerbitkan. Setelah mengedit, periksa sekali lagi.',
                        ),
                  ),
                  Expanded(
                    child: button('Tolak cerita', () => go('di04d', s), white)
                        .explain(
                          'Tolak cerita',
                          'Tuliskan alasan yang membantu penulis memahami apa yang harus diperbaiki.',
                        ),
                  ),
                ],
              ),
            ],
            if (['Tayang', 'Dilaporkan'].contains(s.status))
              next('Turunkan cerita', 'di04e', s).explain(
                'Turunkan cerita',
                'Tarik cerita dari Komunitas dan beri alasan yang dapat dibaca penulis.',
              ),
          ]);
        }
        final redact = id == 'di04c';
        final label = redact ? 'Hasil penyamaran' : 'Alasan untuk penulis';
        return page(
          redact
              ? 'Samarkan informasi'
              : id == 'di04d'
              ? 'Tolak cerita'
              : 'Turunkan cerita',
          [
            field(label, initial: redact ? s.body : '', lines: 6),
            button('Konfirmasi', () {
              if (!valid([label])) return;
              if (redact) {
                s.body = value(label);
              } else {
                s.reason = value(label);
                s.status = id == 'di04d' ? 'Perlu diperbaiki' : 'Diturunkan';
              }
              back();
            }).explain(
              'Konfirmasi',
              redact
                  ? 'Simpan perubahan dan tinjau lagi teks sebelum tayang.'
                  : 'Simpan alasan keputusan. Penulis dapat melihatnya melalui Ceritaku.',
            ),
          ],
        );
      case 'p13a':
      case 'pa06a':
      case 'p14a':
      case 'di02':
        final forParent = ['p13a', 'pa06a'].contains(id);
        final reports = (forParent ? demo.familyReports : demo.reports).where(
          (r) =>
              filter == 0 ||
              (filter == 1 ? r.reply.isEmpty : r.reply.isNotEmpty),
        );
        return page(
          forParent
              ? teacher
                    ? 'Laporan Orang Tua'
                    : 'Laporan Guru BK'
              : teacher
              ? 'Laporan ke Dinas'
              : 'Laporan Guru',
          [
            if (teacher)
              action(
                'Buat laporan',
                () => go(forParent ? 'p13b' : 'p14b'),
                icon: Icons.edit_document,
                color: forParent ? blue : navy,
              ).explain(
                'Buat laporan',
                forParent
                    ? 'Susun laporan perkembangan anak untuk wali yang terhubung.'
                    : 'Sampaikan ringkasan kasus dan kebutuhan tindak lanjut secara resmi kepada Dinas.',
              ),
            if (!family)
              notice(
                forParent
                    ? 'Hanya ringkasan perkembangan yang Anda kirim yang tampil di akun orang tua. Percakapan privat, SOS, dan bukti siswa tetap terlindungi.'
                    : teacher
                    ? 'Gunakan informasi minimum. Jangan salin isi Ruang Cerita atau lampiran privat siswa.'
                    : 'Hanya ringkasan yang dikirim guru. Percakapan privat siswa dan catatan internal tidak dapat dibuka.',
              ),
            if (reports.isEmpty) small('Belum ada laporan pada kategori ini.'),
            for (final r in reports)
              box([
                Row(
                  children: [
                    tag(
                      forParent
                          ? 'Terkirim'
                          : r.reply.isEmpty
                          ? 'Menunggu jawaban'
                          : 'Dijawab',
                      forParent || r.reply.isNotEmpty
                          ? const Color(0xffc2ffce)
                          : peach,
                    ),
                    const Spacer(),
                    small('18 Des 2026'),
                  ],
                ),
                heading(r.title, 18),
                small(
                  forParent
                      ? 'Siswa: Ara Putri · Penerima: Ibu Tia'
                      : teacher
                      ? 'Dinas Perlindungan Anak'
                      : 'Bu Debby · Guru BK · SMKN 1 Jombang',
                ),
                if (!family) Text(r.text),
                if (!teacher || !forParent)
                  button(
                    'Buka laporan',
                    () => go(
                      family
                          ? 'pa06b'
                          : teacher
                          ? 'p14c'
                          : 'di03',
                      r,
                    ),
                    white,
                  ).explain(
                    'Buka laporan',
                    family
                        ? 'Baca laporan perkembangan anak yang dibuat khusus untuk Anda.'
                        : teacher
                        ? 'Lihat tanggapan Dinas untuk laporan yang Anda kirim.'
                        : 'Tinjau isi laporan dan sampaikan jawaban resmi untuk Guru BK.',
                  ),
              ]).explain(
                'Ringkasan laporan',
                forParent
                    ? 'Lihat judul laporan dan pastikan nama anak serta penerima sesuai.'
                    : 'Periksa ringkasan dan status jawaban sebelum membuka laporan.',
              ),
            if (teacher && !forParent)
              button('Koordinasi langsung', () => go('ko01'), white).explain(
                'Koordinasi langsung',
                'Gunakan percakapan kerja untuk membahas langkah berikutnya di luar laporan resmi.',
              ),
          ],
          lower: forParent
              ? null
              : stackItems([
                  small(
                    teacher
                        ? 'Kirim ringkasan terpisah dan baca jawaban Dinas.'
                        : 'Laporan yang sengaja dikirim Guru BK.',
                  ),
                  filters(['Semua', 'Belum dijawab', 'Dijawab']),
                ]),
        );
      case 'p13b':
      case 'p14b':
        final parent = id == 'p13b';
        return page('Buat laporan', [
          info(
            'Penerima',
            parent ? 'Ibu Tia · Wali Ara Putri' : 'Dinas Perlindungan Anak',
          ).explain(
            'Penerima',
            parent
                ? 'Pastikan nama anak dan wali sudah tepat sebelum menulis laporan.'
                : 'Laporan ini ditujukan kepada Dinas. Hanya sertakan informasi yang diperlukan.',
          ),
          if (!flag)
            box([
              field(
                'Judul',
                caption: 'Judul laporan',
                hint: 'Contoh: Arahan pendampingan',
              ),
              field(
                'Ringkasan',
                caption: 'Ringkasan laporan',
                lines: 6,
                hint:
                    'Ceritakan kebutuhan arahan atau koordinasi secara ringkas...',
              ),
              button('Pratinjau', () {
                if (valid(['Judul', 'Ringkasan'])) {
                  flag = true;
                  refresh();
                }
              }).explain(
                'Pratinjau',
                'Tinjau judul dan ringkasan. Anda masih bisa mengedit sebelum mengirim.',
              ),
            ])
          else ...[
            info(value('Judul'), value('Ringkasan')),
            button('Kirim laporan', () {
              (parent ? demo.familyReports : demo.reports).insert(
                0,
                Report(value('Judul'), value('Ringkasan')),
              );
              back();
            }).explain(
              'Kirim laporan',
              'Periksa penerima dan isi laporan sebelum mengirimkannya.',
            ),
            TextButton(
              onPressed: () {
                flag = false;
                refresh();
              },
              child: const Text('Edit'),
            ).explain(
              'Edit',
              'Kembali ke formulir untuk memperbaiki laporan sebelum dikirim.',
            ),
          ],
        ]);
      case 'pa06b':
      case 'di03':
      case 'p14c':
        final r = item as Report;
        return page('Detail laporan', [
          heading('Bu Debby · SMKN 1 Jombang'),
          info(r.title, r.text).explain(
            'Isi laporan',
            family
                ? 'Baca perkembangan anak dan saran dari Guru BK. Gunakan panduan keluarga untuk melanjutkan di rumah.'
                : 'Baca ringkasan dan kebutuhan pendampingan yang disampaikan Guru BK.',
          ),
          if (!family)
            info(
              'Jawaban Dinas',
              r.reply.isEmpty ? 'Menunggu jawaban' : r.reply,
              sky,
            ).explain(
              'Jawaban Dinas',
              'Cek status tanggapan di sini. Bagian ini menampilkan jawaban resmi setelah disimpan oleh Dinas.',
            ),
          if (user.role == 'di') ...[
            field('Jawaban', lines: 4, initial: r.reply),
            button('Simpan jawaban', () {
              if (valid(['Jawaban'])) {
                r.reply = value('Jawaban');
                back();
              }
            }).explain(
              'Simpan jawaban',
              'Jawaban akan muncul di detail laporan Guru BK.',
            ),
          ],
        ]);
      case 'pa01':
        return familyHome();
      default:
        final tip = familyTips[id]!;
        return page(tip.$1, [
          if (id == 'pa02' || id == 'pa03')
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                id == 'pa02' ? 'assets/family.png' : 'assets/support.png',
                height: 193,
                fit: BoxFit.cover,
              ),
            ),
          info(tip.$1, tip.$2).explain(tip.$1, switch (id) {
            'pa02' =>
              'Gunakan panduan ini untuk mengamati perubahan tanpa terburu-buru menyimpulkan penyebabnya.',
            'pa03' =>
              'Coba kalimat ini saat anak ingin didengarkan. Beri anak waktu untuk menjawab.',
            'pa04' =>
              'Pilih satu kebiasaan kecil yang bisa dilakukan bersama di rumah.',
            _ => 'Lihat pendamping sekolah dan cara membuat janji konsultasi.',
          }),
          next('Edukasi keluarga', 'pa08').explain(
            'Edukasi keluarga',
            'Temukan materi lain dari Guru BK dan Dinas untuk mendampingi anak.',
          ),
        ]);
    }
  }
}

const familyTips = {
  'pa02': (
    'Kenali perubahan anak',
    'Perhatikan perubahan kebiasaan. Ajak anak mengobrol tanpa langsung menyimpulkan penyebabnya.',
  ),
  'pa03': (
    'Percakapan suportif',
    '“Aku siap mendengarkan. Kamu ingin ditemani atau mencari jalan keluar bersama?”',
  ),
  'pa04': (
    'Dukungan keluarga',
    'Sepakati waktu singkat setiap hari untuk mendengarkan tanpa gangguan.',
  ),
  'pa05': (
    'Direktori bantuan',
    'Guru BK · Bu Debby, SMKN 1 Jombang. Hubungi sekolah melalui saluran resminya untuk membuat janji.',
  ),
};

part of 'main.dart';

bool validGuardianPhone(String phone) => RegExp(
  r'^(08[0-9]{8,11}|\+?628[0-9]{8,11})$',
).hasMatch(phone.replaceAll(RegExp(r'[\s()-]'), ''));

extension _Accounts on _ScreenState {
  Future<void> chooseAccount() async {
    final selected = await showModalBottomSheet<Account>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              heading('Pilih akun', 20),
              for (final a in demo.accounts.take(5))
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: sky,
                    child: Text(a.name[0]),
                  ),
                  title: Text(
                    a.role == 's' ? a.name.split(' ').first : a.alias,
                  ),
                  subtitle: Text(a.email),
                  onTap: () => Navigator.pop(ctx, a),
                ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    inputs['Email']!.text = selected.email;
    inputs['Kata sandi']!.text = selected.password;
  }

  void submitAccount(bool register) {
    if (!valid([
      'Email',
      'Kata sandi',
      if (register) ...[
        'Nama lengkap',
        'Nama samaran',
        'Kelas',
        'Nama orang tua',
        'No. telp orang tua',
      ],
    ])) {
      return;
    }
    final email = value('Email').toLowerCase();
    Account? a = demo.accounts.where((a) => a.email == email).firstOrNull;
    if (register) {
      if (!validGuardianPhone(value('No. telp orang tua'))) {
        toast('Periksa nomor telepon wali. Gunakan format 08 atau +62.');
        return;
      }
      if (a != null ||
          !RegExp(r'^[a-z0-9._+-]+@rekat\.test$').hasMatch(email) ||
          value('Kata sandi').length < 8) {
        toast(
          'Gunakan email baru @rekat.test dan minimal 8 karakter untuk kata sandi.',
        );
        return;
      }
      a = Account(
        email.split('@').first,
        value('Nama lengkap'),
        's',
        value('Nama samaran'),
        password: value('Kata sandi'),
      );
      a.grade = value('Kelas');
      a.guardian = value('Nama orang tua');
      a.contact = value('No. telp orang tua');
      demo.accounts.add(a);
    }
    if (a == null || a.password != value('Kata sandi')) {
      toast('Email atau kata sandi belum sesuai.');
      return;
    }
    demo.current = a;
    root(a.role == 's' ? 's01a' : a.home);
  }

  Widget auth() {
    if (id == 'a01') {
      return page(
        'Selamat datang',
        [],
        full: fitScreen(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Center(
                child: tag(
                  'PREVENT • PROTECT • EMPOWER',
                  const Color(0xccffffff),
                  ink,
                ),
              ),
              const Spacer(),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const [
                      BoxShadow(
                        offset: Offset(0, 3),
                        blurRadius: 6,
                        color: Color(0x22000000),
                      ),
                    ],
                  ),
                  child: logo(72),
                ),
              ),
              const SizedBox(height: 16),
              Center(child: wordmark(28)),
              const SizedBox(height: 8),
              Text(
                'Dirangkul dulu, berani kemudian.',
                style: type(16),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              action(
                'Masuk',
                () => go('a02'),
                arrow: true,
                color: blue,
                radius: 32,
              ).explain(
                'Selamat datang!',
                'Aku Reka. Ketuk Masuk untuk membuka halaman login. Di sana kamu bisa memilih akunmu.',
                radius: 26,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
    }
    final register = id == 'a03';
    final credentials = [
      field('Email', hint: 'ara.siswa@sekolah.sch.id'),
      field(
        'Kata sandi',
        password: true,
        hint: register ? 'Minimal 8 karakter' : 'Masukkan kata sandi',
      ),
    ];
    if (!register) {
      return page(
        'Masuk ke REKAT',
        [],
        full: fitScreen(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 72),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [logo(28), wordmark(18)],
              ),
              const SizedBox(height: 12),
              Center(child: wave(96)),
              const SizedBox(height: 12),
              Center(child: heading('Masuk ke REKAT', 24)),
              const SizedBox(height: 24),
              stackItems(credentials),
              const SizedBox(height: 16),
              action(
                'Masuk',
                () => submitAccount(false),
                color: blue,
                radius: 28,
              ).explain(
                'Masuk',
                'Jika email dan kata sandi sudah benar, ketuk di sini. REKAT akan membuka beranda sesuai peranmu.',
                radius: 26,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => go('a03'),
                child: Text(
                  'Daftar sebagai siswa',
                  style: type(
                    12,
                    650,
                    teal,
                  ).copyWith(decoration: TextDecoration.underline),
                ),
              ).explain(
                'Daftar sebagai siswa',
                'Belum punya akun? Lengkapi data diri, sekolah, dan kontak wali untuk mendaftar.',
              ),
              TextButton.icon(
                onPressed: chooseAccount,
                icon: const Icon(Icons.manage_accounts_outlined, size: 16),
                label: Text('Pilih akun', style: type(12, 600, muted)),
              ).explain(
                'Pilih akun',
                'Pilih nama untuk mengisi email dan kata sandi otomatis. Kamu bisa mencoba peran lain setelah keluar.',
              ),
            ],
          ),
        ),
      );
    }
    return page(
      'Daftar sebagai siswa',
      [
        heading('Data diri & akun', 16),
        ...credentials,
        field('Nama lengkap', caption: 'Nama asli', hint: 'Ara Putri'),
        stackItems([
          field('Nama samaran', hint: 'Awan'),
          small('Nama ini tampil di Komunitas.'),
        ], 4),
        const Divider(),
        heading('Sekolah', 16),
        Text('Sekolah', style: type(12, 650)),
        panel(
          const Text('SMKN 1 Jombang'),
          color: paper,
          radius: 12,
          pad: 12,
          border: muted,
        ).explain(
          'Sekolah',
          'Sekolah dan Guru BK sudah ditentukan. Kamu tidak perlu mencari pendamping sendiri.',
        ),
        field('Kelas', hint: 'Pilih kelas'),
        const Divider(),
        heading('Orang tua / Wali', 16),
        field(
          'Nama orang tua',
          hint: 'Ibu Tia',
          caption: 'Nama orang tua / wali · wajib',
        ),
        field(
          'No. telp orang tua',
          hint: '0812xxxxxxxx',
          caption: 'Telepon orang tua / wali · wajib',
        ),
        small('Wajib untuk keperluan kontak wali. Nomor tidak dipublikasikan.'),
        action(
          'Daftar dan masuk',
          () => submitAccount(true),
          color: blue,
          radius: 28,
        ).explain(
          'Daftar dan masuk',
          'Periksa kembali data diri dan kontak wali, lalu ketuk untuk masuk ke REKAT.',
          radius: 26,
        ),
      ],
      trailing: tag('Formulir'),
      inset: 24,
    );
  }

  Widget profile() {
    final student = user.role == 's';
    if (id == 's16b') {
      return page('Privasi', [
        SwitchListTile(
          title: const Text('Lokasi perangkat untuk SOS'),
          subtitle: const Text(
            'Izinkan berbagi lokasi saat membutuhkan bantuan',
          ),
          value: user.location,
          onChanged: (v) {
            user.location = v;
            refresh();
          },
        ).explain(
          'Lokasi untuk SOS',
          'Atur pilihan berbagi lokasi saat SOS. Izin perangkat dapat diubah melalui Pengaturan Android.',
        ),
        link('Siapa yang membaca?', 's04', Icons.lock_outline).explain(
          'Privasi percakapan',
          'Buka penjelasan tentang siapa yang bisa membaca cerita dan laporanmu.',
        ),
      ]);
    }
    if (id == 's16c') {
      return page('Tentang REKAT', [
        hero(
          'REKAT',
          'Ruang Edukasi, Kolaborasi, dan Aksi Terpadu Anti Perundungan',
          0,
        ).explain(
          'Kenalan dengan REKAT',
          'Di sini kamu bisa membaca arti nama REKAT dan tujuan aplikasi.',
        ),
        info(
          'Perlindungan berbasis peran',
          'Setiap peran memiliki akses sesuai tugasnya. Percakapan siswa, laporan wali, dan koordinasi ditampilkan di ruang terpisah.',
        ).explain(
          'Akses sesuai peran',
          'Kenali pembagian akses untuk siswa, Guru BK, Dinas, dan orang tua.',
        ),
      ]);
    }
    final edit = {
      's': 's16d',
      'di': 'di10',
      'p': 'p11b',
      'pa': 'pa07b',
    }[user.role]!;
    final teacher = user.role == 'p';
    final agency = user.role == 'di';
    Widget avatar(double size) => teacher || agency || user.profilePhoto != null
        ? profileAvatar(size, user.profilePhoto, user.profilePhotoRemoved)
        : CircleAvatar(
            backgroundColor: white,
            radius: size / 2,
            child: CircleAvatar(
              backgroundColor: cream,
              radius: size / 2 - 2,
              child: heading(user.name.characters.first, 22),
            ),
          );
    if (id == edit) {
      if (teacher || agency) return staffProfileEditor();
      return page('Edit profil', [
        box([
          if (student) profilePhotoEditor() else Center(child: avatar(96)),
          field('Nama lengkap', initial: user.name),
          if (student) field('Kelas', initial: user.grade),
          info('Email', user.email, sky).explain(
            'Email akun',
            'Email ini dipakai untuk masuk dan tidak bisa diubah di halaman profil.',
          ),
          if (student) field('Nama samaran', initial: user.alias),
          field('Nomor telepon', initial: user.phone),
          if (student) ...[
            heading('Kontak wali · wajib'),
            const Text(
              'Isi kontak wali agar sekolah dapat menghubunginya bila diperlukan.',
            ),
            field(
              'Nama wali',
              initial: user.guardian,
              caption: 'Nama wali · wajib',
            ),
            field(
              'Telepon wali',
              initial: user.contact,
              caption: 'Telepon wali · wajib',
            ),
            const Text('Kontak ini tidak menghubungkan akun wali.'),
            if (profileFormError case final error?)
              Semantics(
                liveRegion: true,
                child: Text(error, style: type(13, 600, red)),
              ),
          ],
          button('Simpan perubahan', () {
            if (choosingProfilePhoto) return;
            if (!valid([
              'Nama lengkap',
              if (student) ...['Nama samaran', 'Nama wali', 'Telepon wali'],
            ])) {
              return;
            }
            if (student && !validGuardianPhone(value('Telepon wali'))) {
              toast(
                'Periksa nomor wali. Gunakan 08 atau +62 diikuti nomor aktif yang valid.',
              );
              return;
            }
            user.name = value('Nama lengkap');
            user.phone = value('Nomor telepon');
            if (student) {
              user.alias = value('Nama samaran');
              if (value('Kelas').isNotEmpty) user.grade = value('Kelas');
              user.guardian = value('Nama wali');
              user.contact = value('Telepon wali');
              saveProfilePhoto();
            }
            back();
          }).explain(
            'Simpan perubahan',
            'Periksa isianmu lalu ketuk di sini untuk memperbarui profil.',
          ),
        ]),
      ]);
    }
    Widget detail(String label, String value) => stackItems([
      heading(label, 14),
      Text(value.isEmpty ? 'Belum diisi' : value),
    ], 1);
    return page(agency ? 'Profil Dinas' : 'Profil', [
      if (student)
        panel(
          Stack(
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SvgPicture.asset(
                  'assets/clouds.svg',
                  fit: BoxFit.fitWidth,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(19),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 7,
                        children: [
                          avatar(49),
                          heading(user.name, 27),
                          tag(
                            'Nama samaran  ${user.alias}',
                            const Color(0xfffffbe5),
                          ),
                          tag(
                            '${user.grade} · SMKN 1 Jombang',
                            const Color(0xfffffbe5),
                          ),
                        ],
                      ),
                    ),
                    wave(108),
                  ],
                ),
              ),
            ],
          ),
          gradient: skyGradient,
          radius: 26,
          pad: 0,
        ).explain(
          'Identitasmu',
          'Cek nama, nama samaran, dan kelas. Saat berbagi di Komunitas, teman hanya melihat nama samaranmu.',
        )
      else
        panel(
          Row(
            spacing: 14,
            children: [
              avatar(64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    heading(user.name, 18),
                    small(
                      teacher
                          ? 'Guru BK • SMKN 1 Jombang'
                          : agency
                          ? 'Dinas Perlindungan Anak'
                          : 'Orang Tua · Ara Putri',
                    ),
                  ],
                ),
              ),
            ],
          ),
          gradient: const LinearGradient(colors: [sky, Color(0xffc6ebff)]),
          radius: 24,
          pad: 18,
        ).explain(
          'Identitas akun',
          'Pastikan nama dan penugasan sesuai dengan akun yang Anda gunakan.',
        ),
      action(
        'Edit profil',
        () => go(edit),
        icon: Icons.edit_outlined,
        height: 45,
      ).explain(
        'Edit profil',
        'Perbarui nama dan nomor telepon di sini. Siswa juga bisa mengubah nama samaran.',
      ),
      box([
        heading('Informasi kontak'),
        detail('Email', user.profileEmail ?? user.email),
        detail('Nomor telepon', user.phone),
      ], gap: 12).explain(
        'Informasi kontak',
        'Cek email yang dipakai untuk masuk dan nomor telepon yang tercatat.',
      ),
      if (student) ...[
        box([
          heading('Informasi orang tua / wali'),
          detail('Nama orang tua / wali', user.guardian),
          detail('Nomor telepon orang tua / wali', user.contact),
        ], gap: 12).explain(
          'Kontak wali',
          'Kontak wali wajib diisi agar dapat dihubungi saat diperlukan. Kontak ini tidak memberi akses ke chat kamu.',
        ),
        const SizedBox(height: 12),
        stackItems([
          heading('Aktivitasku'),
          Row(
            spacing: 10,
            children: [
              service(
                'Ceritaku',
                's08',
                peach,
                const Icon(Icons.edit_note),
                height: 95,
              ),
              service(
                'Notifikasi',
                's17',
                lilac,
                const Icon(Icons.notifications_outlined),
                height: 95,
              ),
            ],
          ),
          link('Riwayat SOS', 's12a', Icons.history).explain(
            'Riwayat SOS',
            'Lihat waktu dan perkembangan setiap permintaan bantuanmu.',
          ),
          heading('Akun dan bantuan'),
          link('Privasi', 's16b', Icons.lock_outline).explain(
            'Privasi',
            'Atur pilihan lokasi saat SOS dan lihat batas akses chat.',
          ),
          link('Ulangi panduan', 's01a', Icons.help_outline).explain(
            'Ulangi pengenalan',
            'Ingin bertemu Reka lagi? Ketuk di sini untuk mengulang tiga halaman pengenalan siswa.',
          ),
          link('Tentang REKAT', 's16c', Icons.info_outline).explain(
            'Tentang REKAT',
            'Kenali tujuan REKAT dan pembagian akses tiap peran.',
          ),
        ]),
      ] else if (teacher) ...[
        box([
          heading('Penugasan & Kewenangan Aktif', 16),
          small(
            '• Kanal Konsultasi: Sekolah (SMKN 1 Jombang)\n• Routing SOS: Penerima tingkat sekolah\n• Moderasi Komunitas: ditangani oleh Dinas',
          ),
        ]).explain(
          'Kewenangan Guru BK',
          'Periksa pembagian tugas sekolah dan Dinas untuk konsultasi, SOS, serta moderasi.',
        ),
        link(
          'Kelola Materi Edukasi',
          'p10a',
          Icons.play_circle_outline,
        ).explain(
          'Kelola edukasi',
          'Buka materi yang Anda buat untuk siswa dan keluarga.',
        ),
      ] else
        info(
          agency ? 'Penugasan' : 'Akun Anak Terhubung',
          agency ? 'Dinas Perlindungan Anak' : 'Ara Putri · SMKN 1 Jombang',
        ).explain(
          agency ? 'Penugasan' : 'Anak terhubung',
          agency
              ? 'Periksa unit yang terkait dengan akun ini.'
              : 'Laporan Guru BK hanya tersedia untuk anak yang terhubung di sini.',
        ),
      if (student) const SizedBox(height: 12),
      action(
        'Keluar',
        () {
          root('a02');
          demo.current = null;
        },
        color: const Color(0xffffdad6),
        icon: Icons.logout,
        radius: 26,
        fg: const Color(0xff68001a),
      ).explain(
        'Keluar',
        'Akhiri sesi akun ini dan kembali ke halaman masuk untuk berganti peran.',
        radius: 26,
      ),
    ], gap: student ? 2 : 12);
  }
}

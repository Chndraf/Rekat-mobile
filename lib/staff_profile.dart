part of 'main.dart';

const _profileMedia = MethodChannel('id.rekat/profile_media');
const _staffInputBorder = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(11)),
  borderSide: BorderSide(color: Color(0xffb9d6e6)),
);

extension _StaffProfile on _ScreenState {
  Widget profileAvatar(double size, Uint8List? photo, bool removed) {
    if (photo == null && !removed && ['p', 'di'].contains(user.role)) {
      return portrait('debby', size, agency: user.role == 'di');
    }
    final name = user.name.replaceFirst(RegExp(r'^(Bu|Ibu|Pak|Bapak)\s+'), '');
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xffd5ecff),
      foregroundImage: photo == null ? null : MemoryImage(photo),
      child: photo == null ? heading(name.characters.first, size * .29) : null,
    );
  }

  Future<void> chooseProfilePhoto() async {
    refresh(() {
      choosingProfilePhoto = true;
      profileFormError = null;
    });
    try {
      final result = await _profileMedia.invokeMapMethod<String, Object?>(
        'pick',
      );
      if (result == null || !mounted) return;
      final photo = result['bytes']! as Uint8List;
      final codec = await ui.instantiateImageCodec(photo, targetWidth: 384);
      try {
        final frame = await codec.getNextFrame();
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
      if (!mounted) return;
      refresh(() {
        draftProfilePhoto = photo;
        draftPhotoRemoved = false;
        profilePhotoFilename = result['name'] as String?;
      });
    } on PlatformException catch (error) {
      if (mounted) {
        refresh(
          () => profileFormError = error.message ?? 'Foto tidak bisa dibuka.',
        );
      }
    } on MissingPluginException {
      if (mounted) {
        refresh(() => profileFormError = 'Pemilih foto tersedia di Android.');
      }
    } catch (_) {
      if (mounted) refresh(() => profileFormError = 'Foto tidak bisa dibuka.');
    } finally {
      if (mounted) refresh(() => choosingProfilePhoto = false);
    }
  }

  void saveStaffProfile() {
    final name = value('Nama lengkap');
    final email = value('Email');
    if (name.isEmpty) {
      refresh(() => profileFormError = 'Nama lengkap wajib diisi.');
      return;
    }
    if (email.isNotEmpty && !RegExp(r'^[^\s@]+@[^\s@]+$').hasMatch(email)) {
      refresh(() => profileFormError = 'Masukkan alamat email yang valid.');
      return;
    }
    user.name = name;
    user.profileEmail = email;
    user.phone = value('Nomor telepon (opsional)');
    saveProfilePhoto();
    back();
  }

  void saveProfilePhoto() {
    if (draftPhotoRemoved || draftProfilePhoto != null) {
      user.profilePhoto = draftProfilePhoto;
      user.profilePhotoRemoved = draftPhotoRemoved;
    }
  }

  Widget profilePhotoEditor() {
    final removed =
        draftPhotoRemoved ||
        (draftProfilePhoto == null && user.profilePhotoRemoved);
    return stackItems([
      Center(
        child: profileAvatar(
          96,
          removed ? null : draftProfilePhoto ?? user.profilePhoto,
          removed,
        ),
      ),
      stackItems([
        Text('Foto profil', style: type(13, 650, navy)),
        panel(
          Row(
            spacing: 8,
            children: [
              Text('Pilih file', style: type(13, 650, teal)),
              Expanded(
                child: Text(
                  choosingProfilePhoto
                      ? 'Membuka pemilih foto…'
                      : profilePhotoFilename ?? 'Tidak ada file dipilih',
                  overflow: TextOverflow.ellipsis,
                  style: type(12, 500, muted),
                ),
              ),
            ],
          ),
          color: const Color(0xfff5faff),
          border: const Color(0xffb9d6e6),
          radius: 11,
          pad: 11,
          tap: choosingProfilePhoto ? null : chooseProfilePhoto,
        ),
      ], 5).explain(
        'Foto profil',
        'Pilih PNG, JPG, atau WebP dengan ukuran maksimal 5 MB.',
      ),
      Center(
        child: action(
          'Hapus foto',
          () {
            if (choosingProfilePhoto) return;
            refresh(() {
              draftProfilePhoto = null;
              draftPhotoRemoved = true;
              profilePhotoFilename = null;
              profileFormError = null;
            });
          },
          color: white,
          fg: teal,
          height: 38,
          radius: 13,
        ),
      ),
      Center(child: small('PNG, JPG, atau WebP · maksimal 5 MB')),
    ], 10);
  }

  Widget staffField(
    String label,
    String initial, {
    int? limit,
    bool readOnly = false,
    TextInputType? keyboard,
    String? helper,
    required String tip,
  }) => stackItems([
    Text(label, style: type(13, 650, navy)),
    TextField(
      controller: inputs.putIfAbsent(
        label,
        () => TextEditingController(text: initial),
      ),
      readOnly: readOnly,
      keyboardType: keyboard,
      inputFormatters: [
        if (limit != null) LengthLimitingTextInputFormatter(limit),
      ],
      style: type(14, 500, readOnly ? const Color(0xff597080) : ink),
      decoration: InputDecoration(
        isDense: true,
        constraints: const BoxConstraints(minHeight: 44),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 10,
        ),
        enabledBorder: _staffInputBorder,
        fillColor: readOnly ? const Color(0xfff1f4f7) : const Color(0xfff5faff),
      ),
    ),
    if (helper != null) small(helper),
  ], 5).explain(label, tip);

  Widget staffProfileEditor() {
    final teacher = user.role == 'p';
    return page(
      'Edit profil',
      [
        panel(
          stackItems([
            profilePhotoEditor(),
            staffField(
              'Nama lengkap',
              user.name,
              limit: 70,
              tip: 'Isi nama yang akan tampil pada profil.',
            ),
            staffField(
              'Email',
              user.profileEmail ?? user.email,
              limit: 100,
              keyboard: TextInputType.emailAddress,
              tip: 'Perbarui alamat email kontak yang tampil pada profil.',
            ),
            staffField(
              'Nomor telepon (opsional)',
              user.phone,
              limit: 25,
              keyboard: TextInputType.phone,
              tip: 'Tambahkan nomor yang dapat dihubungi bila diperlukan.',
            ),
            if (teacher)
              staffField(
                'Sekolah',
                'SMKN 1 Jombang',
                readOnly: true,
                helper: 'Sekolah mengikuti data penugasan akun.',
                tip: 'Sekolah ditentukan berdasarkan penugasan akun Guru BK.',
              )
            else
              staffField(
                'Instansi',
                'Dinas Perlindungan Anak',
                readOnly: true,
                tip: 'Instansi ditentukan berdasarkan penugasan akun Dinas.',
              ),
            if (profileFormError case final error?)
              Semantics(
                liveRegion: true,
                child: Text(error, style: type(13, 600, red)),
              ),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  flex: 5,
                  child: action(
                    'Batal',
                    back,
                    color: white,
                    fg: teal,
                    radius: 13,
                    height: 44,
                  ),
                ),
                Expanded(
                  flex: 8,
                  child: action(
                    'Simpan perubahan',
                    () {
                      if (!choosingProfilePhoto) saveStaffProfile();
                    },
                    radius: 13,
                    height: 44,
                  ),
                ),
              ],
            ).explain(
              'Simpan atau batalkan',
              'Simpan perubahan untuk memperbarui profil atau pilih Batal untuk kembali.',
            ),
          ], 13),
          radius: 18,
        ),
      ],
      header: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [paper, Color(0xfffff1dd)]),
          border: Border(bottom: BorderSide(color: line)),
        ),
        child: Row(
          spacing: 10,
          children: [
            backButton(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heading('Edit profil', 18),
                  small(teacher ? 'Guru BK' : 'Dinas'),
                ],
              ),
            ),
            help(),
          ],
        ),
      ),
    );
  }
}

part of 'main.dart';

extension _EducationPages on _ScreenState {
  Widget education() {
    final teacher = user.role == 'p';
    final family = user.role == 'pa';
    final manager = teacher || user.role == 'di';
    final list = demo.lessons.where(
      (l) => manager ? l.owner == user.role : l.family == family && l.live,
    );
    void save(Lesson lesson, bool publish) {
      if (item is Lesson) demo.lessons.remove(item);
      lesson.live = publish;
      demo.lessons.insert(0, lesson);
      root(teacher ? 'p10a' : 'di06a');
    }

    switch (id) {
      case 's15a':
      case 's15b':
      case 'pa08':
      case 'p10a':
      case 'di06a':
        if (manager) {
          final items = list.where(
            (l) =>
                (filter == 0 || (filter == 1 ? !l.live : l.live)) &&
                (choice == null || l.family == (choice == 'Orang Tua/Wali')),
          );
          final editor = teacher ? 'p10b' : 'di06b';
          return page(
            'Kelola Edukasi',
            [
              Wrap(
                spacing: 6,
                children: [
                  for (final label in ['Siswa', 'Orang Tua/Wali'])
                    ChoiceChip(
                      label: Text(label),
                      selected: choice == label,
                      onSelected: (v) {
                        choice = v ? label : null;
                        refresh();
                      },
                      selectedColor: blue,
                      backgroundColor: white,
                      showCheckmark: false,
                    ),
                ],
              ).explain(
                'Pembaca',
                'Pilih Siswa atau Orang Tua/Wali untuk menyaring materi. Ketuk pilihan yang sama untuk menampilkan keduanya.',
              ),
              action(
                'Buat konten edukasi',
                () => go(editor),
                icon: Icons.add,
              ).explain(
                'Buat konten edukasi',
                'Mulai materi baru untuk pembaca pilihan Anda. Siapkan ringkasan dan satu pertanyaan kuis.',
              ),
              if (items.isEmpty)
                info(
                  'Belum ada materi',
                  'Pilih filter lain atau buat konten edukasi.',
                ),
              for (final l in items)
                box([
                  Row(
                    children: [
                      tag(
                        l.live ? 'Terbit' : 'Draf',
                        l.live ? const Color(0xffc2ffce) : cream,
                      ),
                      const Spacer(),
                      small(l.family ? 'Orang Tua/Wali' : 'Siswa'),
                    ],
                  ),
                  heading(l.title, 18),
                  small('${roles[user.role]} · Materi dan kuis'),
                  Text(l.summary),
                  button('Edit materi', () => go(editor, l), white),
                ]).explain(
                  'Materi Anda',
                  'Lihat status dan pembaca setiap materi. Pilih Edit materi untuk mengubah isi, kuis, atau menerbitkan draf.',
                ),
            ],
            lower: stackItems([
              small('Materi siswa dan keluarga dari ${roles[user.role]}.'),
              filters(['Semua', 'Draf', 'Terbit']),
            ]),
          );
        }
        final category = id == 's15b';
        return page(
          family
              ? 'Edukasi keluarga'
              : category
              ? 'Candaan vs Perundungan'
              : 'Ruang Edukasi',
          [
            if (!category) ...[
              heading('Materi dari Dinas & Guru'),
              for (final l in list)
                link(
                  l.title,
                  family || l.owner == 'di' ? 'edu01' : 's15c',
                  Icons.play_circle_outline,
                  '${roles[l.owner]} · 1 kuis',
                  white,
                  l,
                ).explain(
                  'Materi dari Dinas & Guru',
                  'Buka kartu untuk membaca materi dan menjawab kuis. Nama di bawah judul menunjukkan pembuat materi.',
                ),
            ],
            if (family) ...[
              for (final (route, asset, title) in [
                ('pa03', 'support', 'Ketika anak mulai bercerita'),
                ('pa02', 'family', 'Kenali perubahan anak'),
              ])
                panel(
                  Row(
                    spacing: 12,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          'assets/$asset.png',
                          fit: BoxFit.cover,
                          height: 72,
                          width: 96,
                        ),
                      ),
                      Expanded(child: heading(title, 16)),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  tap: () => go(route),
                  pad: 14,
                ).explain(
                  title,
                  route == 'pa03'
                      ? 'Lihat contoh kalimat saat anak ingin bercerita.'
                      : 'Kenali perubahan kebiasaan anak dan cara mengajak bicara.',
                ),
              link(
                'Dukungan keluarga',
                'pa04',
                Icons.family_restroom,
                'Langkah pendampingan',
              ).explain(
                'Dukungan keluarga',
                'Temukan cara menyediakan waktu agar anak merasa nyaman saat bercerita.',
              ),
              link(
                'Direktori bantuan',
                'pa05',
                Icons.support,
                'Referensi pendampingan',
              ).explain(
                'Direktori bantuan',
                'Cari rujukan untuk menghubungi pendamping di sekolah.',
              ),
            ] else ...[
              const SizedBox(height: 0),
              small('Video singkat & kuis pemahaman'),
              panel(
                stackItems([
                  poster(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: stackItems([
                      Row(
                        spacing: 6,
                        children: [tag('Video pilihan', lilac), tag('2 soal')],
                      ),
                      heading('Cuma bercanda?', 18),
                      small('0:16 · 2 soal · Kenali batas candaan yang aman'),
                    ], 4),
                  ),
                ]),
                radius: 28,
                pad: 0,
                tap: () => go('s15c', demo.videos.first),
              ).explain(
                'Video pilihan',
                'Ketuk untuk mengenali batas candaan lewat cerita singkat. Setelah menonton, coba dua soal dari Reka.',
                radius: 28,
              ),
              link(
                'Saat grup mulai mengejek',
                's15c',
                Icons.play_circle_outline,
                '0:16 · 2 soal',
                white,
                demo.videos.last,
              ).explain(
                'Saat grup mulai mengejek',
                'Pilih video kedua untuk belajar cara mendukung teman saat ada ejekan di grup.',
              ),
              if (!category)
                link(
                  'Candaan vs Perundungan',
                  's15b',
                  Icons.category_outlined,
                ).explain(
                  'Kategori',
                  'Lihat kedua video bertema candaan dan perundungan di satu halaman.',
                ),
            ],
          ],
          lower: family ? small('Rumah REKAT') : null,
        );
      case 'p10b':
      case 'di06b':
        final old = item as Lesson?;
        final audience = choice ?? ((old?.family ?? false) ? 'Wali' : 'Siswa');
        const fields = [
          'Judul materi',
          'Ringkasan',
          'Pertanyaan',
          'Jawaban benar',
          'Pilihan lain',
        ];
        final defaults = [
          old?.title,
          old?.summary,
          old?.question,
          old?.answer,
          old?.other,
        ];
        Lesson read() => Lesson(
          user.role,
          value(fields[0]),
          value(fields[1]),
          value(fields[2]),
          value(fields[3]),
          value(fields[4]),
          family: audience == 'Wali',
        );
        return page('Buat / edit edukasi', [
          box([
            heading('Informasi materi'),
            field(
              fields[0],
              initial: defaults[0] ?? '',
              hint: 'Contoh: Cara aman mendukung teman',
            ),
            small('Target audiens'),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Siswa', label: Text('Siswa')),
                ButtonSegment(value: 'Wali', label: Text('Orang Tua')),
              ],
              selected: {audience},
              onSelectionChanged: (s) {
                choice = s.first;
                refresh();
              },
            ).explain(
              'Target audiens',
              'Pilih siapa yang akan melihat materi setelah terbit. Sesuaikan bahasa dengan usia pembacanya.',
            ),
            field(
              fields[1],
              initial: defaults[1] ?? '',
              lines: 6,
              hint: 'Ringkasan atau transkrip pembelajaran...',
            ),
          ]),
          box([
            heading('Kuis pemahaman'),
            for (final (i, label) in fields.indexed.skip(2))
              field(label, initial: defaults[i] ?? ''),
          ]),
          button(teacher ? 'Pratinjau' : 'Terbitkan', () {
            if (!valid(fields)) return;
            if (teacher) {
              go('p10c', (old, read()));
            } else {
              save(read(), true);
            }
          }).explain(
            teacher ? 'Pratinjau' : 'Terbitkan',
            teacher
                ? 'Periksa isi dan kunci jawaban sebelum terbit.'
                : 'Tampilkan materi kepada kelompok pembaca yang sudah dipilih.',
          ),
          TextButton(
            onPressed: () {
              if (valid(fields)) save(read(), false);
            },
            child: const Text('Simpan draf'),
          ).explain(
            'Simpan draf',
            'Simpan formulir yang sudah lengkap tanpa menayangkannya. Cari kembali dengan filter Draf.',
          ),
        ]);
      case 'p10c':
        final (old, l) = item as (Lesson?, Lesson);
        return page('Pratinjau edukasi', [
          info(l.title, l.summary).explain(
            'Pratinjau materi',
            'Baca ulang judul dan ringkasan. Gunakan tombol kembali jika ingin mengubahnya.',
          ),
          info(l.question, l.answer).explain(
            'Kunci jawaban',
            'Pastikan jawaban yang ditampilkan sesuai dengan pertanyaan dan isi pelajaran.',
          ),
          button('Terbitkan', () {
            if (old != null) demo.lessons.remove(old);
            save(l, true);
          }).explain(
            'Terbitkan',
            'Tampilkan materi beserta kuis di ruang edukasi pembaca yang sudah dipilih.',
          ),
        ]);
      case 's15d':
      case 's15c':
      case 'edu01':
        final l = item as Lesson;
        final video = demo.videos.contains(l);
        if (id == 's15d' || flag) {
          final first = video && filter == 0;
          final question = first
              ? (l == demo.videos.first
                    ? 'Kapan candaan berubah menjadi perundungan?'
                    : 'Apa yang sebaiknya dihindari di grup?')
              : l.question;
          final answer = first
              ? (l == demo.videos.first
                    ? 'Saat dilakukan berulang dan membuat teman takut, malu, atau meminta berhenti'
                    : 'Menyebarkan ejekan')
              : l.answer;
          final options = first
              ? (l == demo.videos.first
                    ? [
                        'Saat semua teman ikut tertawa dengan nyaman',
                        answer,
                        'Saat dilakukan di jam istirahat sekolah',
                      ]
                    : ['Mendukung teman', answer, 'Menghubungi Guru BK'])
              : [l.answer, l.other];
          final correct = choice == answer;
          return page(
            'Kuis Pemahaman',
            [
              LinearProgressIndicator(
                value: first ? .5 : 1,
                minHeight: 8,
                color: blue,
                backgroundColor: line,
                borderRadius: BorderRadius.circular(10),
              ).explain(
                'Progres kuis',
                'Garis biru menunjukkan posisi soal yang sedang kamu kerjakan.',
              ),
              box([
                heading(question, 18).explain(
                  'Baca pertanyaan',
                  'Ingat lagi pesan utama materi. Pilih jawaban yang menurutmu paling sesuai.',
                ),
                for (final (i, a) in options.indexed)
                  panel(
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: white,
                          child: heading('ABC'[i], 12),
                        ),
                        Expanded(child: Text(a)),
                      ],
                    ),
                    pad: 13,
                    color: choice == a
                        ? (correct ? const Color(0xffc2ffce) : blush)
                        : paper,
                    tap: () {
                      choice = a;
                      refresh();
                    },
                  ).explain(
                    'Pilih jawaban',
                    'Ketuk salah satu pilihan untuk melihat hasil dan penjelasan. Jawaban benar membuka soal berikutnya jika masih ada.',
                  ),
              ]),
              if (choice != null) ...[
                info(
                  correct ? 'Tepat sekali!' : 'Coba lagi, ya',
                  l.summary,
                  sky,
                ),
                button(first && correct ? 'Lanjut' : 'Ulangi kuis', () {
                  filter = first && correct ? 1 : 0;
                  choice = null;
                  refresh();
                }).explain(
                  'Langkah selanjutnya',
                  'Setelah menjawab, lanjutkan ke soal berikutnya atau ulangi kuis.',
                ),
              ],
            ],
            trailing: tag(video ? '${filter + 1} dari 2' : '1 dari 1'),
          );
        }
        return page(video ? 'Video Edukasi · 0:16' : 'Materi Edukasi', [
          heading(l.title, 24),
          StoryPlayer(l).explain(
            'Putar materi',
            'Ketuk gambar untuk memulai. Ketuk lagi untuk menjeda, atau pilih Ulang untuk menonton dari awal.',
            radius: 26,
          ),
          box(
            [heading('Poin utama', 16), small(l.summary, navy)],
            color: sky,
            pad: 12,
          ).explain(
            'Poin utama',
            'Gunakan ringkasan ini untuk mengingat hal penting sebelum kuis.',
          ),
          if (!family)
            action(
              'Butuh teman cerita? Buka Ruang Cerita',
              () => go('s03'),
              color: mist,
              radius: 26,
            ).explain(
              'Butuh teman cerita?',
              'Jika topik ini mengingatkanmu pada pengalaman pribadi, kamu bisa bercerita kepada Guru BK di sini.',
            ),
          button('Mulai kuis', () {
            if (family) {
              flag = true;
              refresh();
            } else {
              go('s15d', l);
            }
          }).explain(
            'Mulai kuis',
            'Uji pemahamanmu setelah belajar. Kamu bisa mencoba lagi kapan saja.',
          ),
        ]);
      default:
        throw StateError(id);
    }
  }
}

/// Offline storyboard for the prototype, which has no bundled video files.
class StoryPlayer extends StatefulWidget {
  const StoryPlayer(this.lesson, {super.key});
  final Lesson lesson;
  @override
  State<StoryPlayer> createState() => _StoryPlayerState();
}

class _StoryPlayerState extends State<StoryPlayer>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final l = widget.lesson;
      final i = (controller.value * 4).floor().clamp(0, 3);
      final active = controller.isAnimating;
      void toggle() {
        setState(() {
          if (active) {
            controller.stop();
          } else {
            controller.forward(
              from: controller.isCompleted ? 0 : controller.value,
            );
          }
        });
      }

      return panel(
        stackItems([
          if (controller.value == 0 || controller.isCompleted)
            poster(large: true)
          else
            ColoredBox(
              color: sky,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: stackItems([
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 450),
                    child: Image.asset(
                      'assets/reka-${poses[i]}.png',
                      key: ValueKey(i),
                      height: 122,
                    ),
                  ),
                  Text(
                    [l.title, l.summary, l.question, 'Siap mencoba kuis?'][i],
                    textAlign: TextAlign.center,
                    style: type(16, 650),
                  ),
                ]),
              ),
            ),
          LinearProgressIndicator(
            value: controller.value,
            color: blue,
            backgroundColor: muted,
          ),
          Row(
            children: [
              IconButton(
                onPressed: toggle,
                tooltip: active ? 'Jeda' : 'Putar',
                icon: Icon(
                  active ? Icons.pause : Icons.play_arrow,
                  color: white,
                ),
              ),
              Text(
                '0:${(controller.value * 16).floor().toString().padLeft(2, "0")} / 0:16',
                style: type(12, 650, white).copyWith(fontFamily: 'Mono'),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => controller.forward(from: 0),
                child: Text('Ulang', style: type(12, 650, white)),
              ),
            ],
          ),
        ], 0),
        color: ink,
        border: null,
        radius: 26,
        pad: 0,
        tap: toggle,
      );
    },
  );
}

Widget poster({bool large = false}) => AspectRatio(
  aspectRatio: 16 / 9,
  child: Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: Image.asset(
          'assets/classroom.png',
          fit: BoxFit.cover,
          color: const Color(0x55000000),
          colorBlendMode: BlendMode.srcOver,
        ),
      ),
      CircleAvatar(
        radius: large ? 28 : 24,
        backgroundColor: large ? blue : white,
        child: const Icon(Icons.play_arrow, color: navy, size: 28),
      ),
      if (!large)
        Positioned(
          bottom: 8,
          right: 8,
          child: tag('0:16', Colors.black54, white),
        )
      else
        Positioned(
          bottom: 20,
          child: tag('Ketuk untuk memutar', Colors.black54, white),
        ),
    ],
  ),
);

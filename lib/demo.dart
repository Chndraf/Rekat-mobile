import 'dart:typed_data';

// IDs follow the original HTML folders. Only walkthrough flags go to disk.
class Account {
  Account(
    this.id,
    this.name,
    this.role,
    this.alias, {
    this.password = 'Rekat123!',
  });
  final String id, role, password;
  String name, alias, grade = 'XI B';
  String phone = '', guardian = '', contact = '';
  String? profileEmail;
  Uint8List? profilePhoto;
  bool profilePhotoRemoved = false;
  bool location = false;
  String get email => '$id@rekat.test';
  String get home => role == 's' ? 's02' : '${role}01';
  bool allows(String page) {
    final group = page.split(RegExp('[0-9]')).first;
    return group == role ||
        (group == 'ko' && ['p', 'di'].contains(role)) ||
        (group == 'edu' && ['s', 'pa'].contains(role));
  }
}

class Story {
  Story(this.author, this.alias, this.body, [this.status = 'Ditinjau']);
  final String author, alias;
  String body, status, reason = '';
  final supporters = <String>{};
  final comments = <String>[];
}

class Report {
  Report(this.title, this.text);
  final String title, text;
  String reply = '';
}

class Lesson {
  Lesson(
    this.owner,
    this.title,
    this.summary,
    this.question,
    this.answer,
    this.other, {
    this.family = false,
    this.live = true,
  });
  final String owner, title, summary, question, answer, other;
  final bool family;
  bool live;
}

class Alert {
  Alert(this.student, this.time);
  final String student, time;
  String status = 'Menunggu konfirmasi', evidence = '';
  bool mistake = false;
}

class Demo {
  final accounts = [
    Account('putra', 'Raka Pratama', 's', 'Langit'),
    Account('putri', 'Ara Putri', 's', 'Awan'),
    Account('guru', 'Bu Debby', 'p', 'Guru BK'),
    Account('dinas', 'Ibu Ratna', 'di', 'Dinas'),
    Account('wali', 'Ibu Tia', 'pa', 'Orang Tua'),
  ];
  Account? current;
  final messages = <String, List<(String, String)>>{
    'putri': [
      (
        'putri',
        'Halo Bu Debby, akhir-akhir ini aku merasa canggung saat kerja kelompok di kelas.',
      ),
      (
        'guru',
        'Terima kasih sudah cerita, Ara. Ibu siap mendengarkan. Bagian mana yang paling membuatmu tidak nyaman?',
      ),
    ],
  };
  final notes = <String, List<String>>{};
  final drafts = <String, String>{};
  final alerts = [Alert('putri', '18 Des 2026 · 10.22')];
  final stories = [
    Story(
      '',
      'Langit Senja',
      'Dulu aku sering dipanggil dengan sebutan yang bikin minder. Setelah berani cerita ke Guru BK, teman-teman mulai diajak diskusi soal empati. Ternyata kita gak sendirian.',
      'Tayang',
    ),
    Story(
      '',
      'Bintang Pagi',
      'Buat teman-teman yang lagi ngerasa tertekan, tetap semangat ya. Menemani teman yang lagi duduk sendirian di kantin ternyata bisa bikin harinya jauh lebih baik.',
      'Tayang',
    ),
    Story(
      '',
      'Pelangi Sore',
      'Hari ini aku belajar untuk mendengarkan teman yang sedang sedih.',
    ),
    Story(
      '',
      'Embun Pagi',
      'Kemarin di kelas XI B aku dipanggil dengan sebutan yang tidak nyaman. Aku ingin teman-teman saling menghargai.',
    ),
    Story(
      '',
      'Bintang Kecil',
      'Hari ini aku belajar mendengarkan teman yang sedang sedih.',
      'Dilaporkan',
    ),
  ];
  final reports = [
    Report(
      'Arahan pendampingan kelompok kelas',
      'Ada ejekan berulang di grup kelas. Sekolah sudah menawarkan pendampingan. Kami membutuhkan arahan untuk langkah pencegahan berikutnya.',
    ),
  ];
  final familyReports = [
    Report(
      'Perkembangan Ara',
      'Ara mulai aktif berdiskusi dalam kelompok kecil. Di rumah, berikan ruang untuk bercerita tentang harinya.',
    ),
  ];
  final videos = [
    Lesson(
      'p',
      'Cuma bercanda?',
      'Perhatikan perasaan teman. Berhenti ketika teman merasa tidak nyaman.',
      'Bagaimana jika teman merasa tersakiti?',
      'Berhenti dan minta maaf',
      'Terus mengejek',
    ),
    Lesson(
      'di',
      'Saat grup mulai mengejek',
      'Jangan ikut menyebarkan cerita atau foto. Ajak teman mencari bantuan Guru BK.',
      'Bagaimana mendukung teman?',
      'Dengarkan dan jaga privasinya',
      'Bagikan ceritanya ke grup',
    ),
  ];
  final lessons = [
    Lesson(
      'p',
      'Membedakan candaan dan perilaku menyakiti',
      'Perhatikan perasaan teman. Berhenti ketika teman merasa tidak nyaman.',
      'Apa yang dilakukan jika teman merasa tidak nyaman?',
      'Berhenti dan minta maaf',
      'Terus mengejek',
    ),
    Lesson(
      'di',
      'Mendukung teman dengan aman',
      'Dengarkan dan jaga privasi teman. Ajak berbicara dengan Guru BK.',
      'Apa respons yang membantu teman?',
      'Dengarkan dan ajak mencari dukungan',
      'Sebarkan ceritanya',
    ),
    Lesson(
      'p',
      'Mulai percakapan suportif dengan anak',
      'Dengarkan tanpa memotong dan validasi perasaan anak.',
      'Respons awal yang suportif?',
      'Dengarkan dengan tenang',
      'Salahkan anak',
      family: true,
    ),
    Lesson(
      'di',
      'Menciptakan ruang aman di rumah',
      'Sediakan waktu untuk mendengarkan anak. Hargai privasi dan ajak anak mencari bantuan bersama.',
      'Apa respons pertama saat anak ingin bercerita?',
      'Dengarkan tanpa menyela',
      'Langsung menyalahkan',
      family: true,
    ),
  ];
}

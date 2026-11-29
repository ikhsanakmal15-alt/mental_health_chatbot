import '../models/content_item.dart';

/// Kumpulan konten bawaan (offline). Dipakai sebagai cadangan bila server
/// belum menyediakan konten, dan sebagai bahan rotasi harian.
///
/// CATATAN PENELITI: ringkasan ini bersifat edukatif umum. Cocokkan
/// dengan sumber yang tertera (WHO, APA, NSF, Kemenkes) sebelum
/// dicantumkan pada naskah skripsi.
class ContentPool {
  ContentPool._();

  static const _edu =
      'Informasi bersifat edukatif dan bukan pengganti bantuan profesional.';

  // ===========================================================
  // TIPS
  // ===========================================================
  static const List<ContentItem> tips = [
    ContentItem(
      id: 'tip-tidur',
      kind: ContentKind.tip,
      title: 'Tidur Cukup & Teratur',
      category: 'Tidur',
      time: 'malam',
      minutes: 2,
      summary:
          'Orang dewasa umumnya membutuhkan sekitar 7–9 jam tidur per malam agar emosi dan konsentrasi stabil.',
      sections: [
        ContentSection(
          heading: 'Mengapa penting',
          bullets: [
            'Tidur cukup membantu menstabilkan suasana hati',
            'Kurang tidur membuat stres dan cemas terasa lebih berat',
            'Fokus belajar dan daya ingat ikut meningkat',
          ],
        ),
        ContentSection(
          heading: 'Yang bisa dilakukan',
          bullets: [
            'Tidur dan bangun di jam yang hampir sama setiap hari',
            'Kurangi cahaya layar 30 menit sebelum tidur',
            'Hindari begadang berturut-turut untuk mengejar tugas',
          ],
        ),
      ],
      tryNow: 'Malam ini, tentukan jam tidur dan pasang alarm pengingat 30 menit sebelumnya.',
      source: 'National Sleep Foundation; WHO',
    ),
    ContentItem(
      id: 'tip-napas',
      kind: ContentKind.tip,
      title: 'Napas Pelan untuk Menenangkan Diri',
      category: 'Napas',
      time: 'kapan saja',
      minutes: 2,
      summary:
          'Napas yang dibuat lebih lambat membantu tubuh keluar dari mode tegang saat cemas atau kewalahan.',
      sections: [
        ContentSection(
          heading: 'Langkah singkat',
          bullets: [
            'Duduk nyaman, bahu dilemaskan',
            'Tarik napas lewat hidung selama 4 hitungan',
            'Buang pelan lewat mulut selama 6 hitungan',
            'Ulangi 5–8 kali sambil memperhatikan napasmu',
          ],
        ),
        ContentSection(
          text:
              'Jika kepala terasa pusing, kembalikan ke napas biasa. Teknik ini membantu menenangkan, bukan mengobati kecemasan yang berat.',
        ),
      ],
      tryNow: 'Lakukan 5 kali napas pelan sekarang, sebelum membuka tugas berikutnya.',
      source: 'American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'tip-jalan',
      kind: ContentKind.tip,
      title: 'Jalan Santai 20 Menit',
      category: 'Gerak',
      time: 'siang',
      minutes: 2,
      summary:
          'Aktivitas fisik ringan yang rutin berkaitan dengan suasana hati yang lebih baik dan stres yang lebih rendah.',
      sections: [
        ContentSection(
          heading: 'Tidak harus berat',
          bullets: [
            'Jalan kaki di sekitar kampus atau rumah sudah cukup',
            'Mulai 10–20 menit, tambah pelan-pelan',
            'Lebih mudah bertahan jika dilakukan di jam yang sama',
          ],
        ),
        ContentSection(
          text:
              'WHO menganjurkan orang dewasa aktif bergerak secara teratur setiap minggu. Mulailah dari yang terasa ringan.',
        ),
      ],
      tryNow: 'Setelah sesi belajar berikutnya, jalan kaki 10 menit tanpa membawa tugas.',
      source: 'WHO; American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'tip-fokus',
      kind: ContentKind.tip,
      title: 'Fokus 25 Menit, Istirahat 5',
      category: 'Fokus',
      time: 'siang',
      minutes: 2,
      summary:
          'Belajar dalam blok pendek membuat tugas besar terasa lebih ringan dan mengurangi kebiasaan menunda.',
      sections: [
        ContentSection(
          heading: 'Cara memulai',
          bullets: [
            'Pilih satu tugas saja',
            'Setel timer 25 menit, singkirkan HP dari meja',
            'Istirahat 5 menit: berdiri, minum, regangkan badan',
            'Setelah 4 putaran, istirahat lebih panjang',
          ],
        ),
      ],
      tryNow: 'Pilih tugas terkecil hari ini dan kerjakan hanya satu putaran.',
      source: 'Teknik Pomodoro (Francesco Cirillo)',
    ),
    ContentItem(
      id: 'tip-grounding',
      kind: ContentKind.tip,
      title: 'Grounding 5-4-3-2-1',
      category: 'Napas',
      time: 'kapan saja',
      minutes: 2,
      summary:
          'Cara cepat menarik perhatian kembali ke saat ini ketika pikiran terasa melaju atau panik.',
      sections: [
        ContentSection(
          heading: 'Sebutkan dalam hati',
          bullets: [
            '5 hal yang kamu lihat',
            '4 hal yang kamu sentuh',
            '3 hal yang kamu dengar',
            '2 hal yang kamu cium',
            '1 hal yang kamu rasakan di mulut',
          ],
        ),
      ],
      tryNow: 'Coba satu putaran sekarang, pelan-pelan, tanpa terburu-buru.',
      source: 'Praktik umum terapi kognitif-perilaku',
    ),
    ContentItem(
      id: 'tip-layar',
      kind: ContentKind.tip,
      title: 'Beri Jeda dari Layar',
      category: 'Digital',
      time: 'malam',
      minutes: 2,
      summary:
          'Gulir media sosial tanpa henti sering membuat kita membandingkan diri dan sulit beristirahat.',
      sections: [
        ContentSection(
          heading: 'Kebiasaan kecil',
          bullets: [
            'Matikan notifikasi yang tidak penting',
            'Tentukan jam bebas HP sebelum tidur',
            'Ganti satu sesi gulir dengan membaca atau meregang',
          ],
        ),
      ],
      tryNow: 'Letakkan HP di luar jangkauan tangan selama 20 menit terakhir sebelum tidur.',
      source: 'American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'tip-pesan',
      kind: ContentKind.tip,
      title: 'Kirim Satu Pesan Hangat',
      category: 'Sosial',
      time: 'siang',
      minutes: 1,
      summary:
          'Terhubung dengan orang lain, sekecil apa pun, membantu mengurangi rasa sendirian.',
      sections: [
        ContentSection(
          bullets: [
            'Tanyakan kabar teman yang sudah lama tidak mengobrol',
            'Ajak makan atau belajar bersama',
            'Tidak perlu panjang; yang penting tulus',
          ],
        ),
      ],
      tryNow: 'Kirim satu pesan singkat ke seseorang hari ini.',
      source: 'WHO; American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'tip-syukur',
      kind: ContentKind.tip,
      title: 'Catat 3 Hal Baik Hari Ini',
      category: 'Refleksi',
      time: 'malam',
      minutes: 2,
      summary:
          'Menuliskan hal yang berjalan baik membantu otak tidak hanya terpaku pada yang kurang.',
      sections: [
        ContentSection(
          bullets: [
            'Sebelum tidur, tulis 3 hal baik, sekecil apa pun',
            'Tambahkan satu kalimat tentang mengapa itu terjadi',
            'Lakukan beberapa hari berturut-turut untuk merasakan efeknya',
          ],
        ),
      ],
      tryNow: 'Tulis tiga hal baik hari ini di catatan HP-mu.',
      source: 'Psikologi positif (APA)',
    ),
    ContentItem(
      id: 'tip-cahaya',
      kind: ContentKind.tip,
      title: 'Cari Cahaya Pagi',
      category: 'Tidur',
      time: 'pagi',
      minutes: 1,
      summary:
          'Terkena cahaya alami di pagi hari membantu mengatur ritme tidur-bangun tubuhmu.',
      sections: [
        ContentSection(
          bullets: [
            'Buka tirai atau keluar sebentar 10–15 menit',
            'Lakukan sambil minum atau berjalan santai',
            'Konsisten setiap pagi lebih penting daripada lama',
          ],
        ),
      ],
      tryNow: 'Besok pagi, berdiri di dekat jendela atau teras selama 10 menit.',
      source: 'National Sleep Foundation',
    ),
    ContentItem(
      id: 'tip-sarapan',
      kind: ContentKind.tip,
      title: 'Awali Hari dengan Makan Teratur',
      category: 'Nutrisi',
      time: 'pagi',
      minutes: 1,
      summary:
          'Pola makan yang teratur membantu energi dan konsentrasi lebih stabil sepanjang hari.',
      sections: [
        ContentSection(
          bullets: [
            'Usahakan makan di jam yang kurang lebih sama',
            'Pilih makanan yang mengenyangkan, tidak hanya manis',
            'Bawa air minum agar tidak lupa minum',
          ],
        ),
      ],
      tryNow: 'Siapkan satu makanan ringan dan segelas air sebelum mulai belajar.',
      source: 'Kementerian Kesehatan RI; WHO',
    ),
    ContentItem(
      id: 'tip-satu-tugas',
      kind: ContentKind.tip,
      title: 'Satu Tugas, Satu Waktu',
      category: 'Fokus',
      time: 'pagi',
      minutes: 2,
      summary:
          'Berpindah-pindah tugas membuat pikiran cepat lelah. Fokus pada satu hal sering terasa lebih ringan.',
      sections: [
        ContentSection(
          heading: 'Susun prioritas',
          bullets: [
            'Tulis semua tugas dan tenggatnya',
            'Pilih satu yang paling mendesak',
            'Tutup tab dan aplikasi yang tidak dibutuhkan',
          ],
        ),
      ],
      tryNow: 'Tentukan satu tugas utama untuk hari ini dan tulis di tempat yang terlihat.',
      source: 'American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'tip-peregangan',
      kind: ContentKind.tip,
      title: 'Peregangan 5 Menit',
      category: 'Gerak',
      time: 'siang',
      minutes: 1,
      summary:
          'Duduk lama membuat badan kaku dan pikiran penat. Peregangan singkat membantu menyegarkan.',
      sections: [
        ContentSection(
          bullets: [
            'Putar bahu dan leher perlahan',
            'Regangkan lengan ke atas dan punggung ke belakang',
            'Berdiri dan jalan sebentar setiap 45–60 menit',
          ],
        ),
      ],
      tryNow: 'Berdiri sekarang dan regangkan badan selama satu menit.',
      source: 'WHO',
    ),
    ContentItem(
      id: 'tip-kafein',
      kind: ContentKind.tip,
      title: 'Atur Kafein Setelah Siang',
      category: 'Tidur',
      time: 'siang',
      minutes: 1,
      summary:
          'Kafein yang diminum terlalu sore dapat membuat sulit tidur di malam hari.',
      sections: [
        ContentSection(
          bullets: [
            'Batasi kopi atau minuman berkafein menjelang sore',
            'Perhatikan juga teh, soda, dan minuman energi',
            'Ganti dengan air putih atau teh tanpa kafein',
          ],
        ),
      ],
      tryNow: 'Hari ini, tentukan batas jam terakhir minum kopi.',
      source: 'National Sleep Foundation',
    ),
    ContentItem(
      id: 'tip-sahabat',
      kind: ContentKind.tip,
      title: 'Bicara pada Diri seperti pada Sahabat',
      category: 'Refleksi',
      time: 'malam',
      minutes: 2,
      summary:
          'Kritik keras pada diri sendiri memperberat stres. Sikap yang lebih ramah justru membantu bangkit.',
      sections: [
        ContentSection(
          heading: 'Coba tanyakan',
          bullets: [
            'Apa yang akan kukatakan pada sahabat di posisi ini?',
            'Apakah ini fakta atau hanya asumsiku?',
            'Apa satu langkah kecil yang bisa kulakukan?',
          ],
        ),
      ],
      tryNow: 'Ganti satu kalimat kritik pada dirimu hari ini dengan kalimat yang lebih adil.',
      source: 'American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'tip-bantuan',
      kind: ContentKind.tip,
      title: 'Meminta Bantuan Itu Wajar',
      category: 'Sosial',
      time: 'kapan saja',
      minutes: 2,
      summary:
          'Bercerita kepada orang yang dipercaya atau konselor adalah langkah yang kuat, bukan tanda lemah.',
      sections: [
        ContentSection(
          heading: 'Pertimbangkan bantuan profesional bila',
          bullets: [
            'Perasaan berat berlangsung berminggu-minggu',
            'Mengganggu tidur, makan, atau kuliah',
            'Kamu merasa tidak sanggup menanggungnya sendiri',
          ],
        ),
        ContentSection(
          text:
              'Jika muncul pikiran untuk menyakiti diri, segera hubungi orang terdekat atau Healing119 (119, ekstensi 8).',
        ),
      ],
      tryNow: 'Buka menu Konselor dan lihat kontak yang bisa kamu hubungi.',
      source: 'WHO; Kementerian Kesehatan RI',
    ),
  ];

  // ===========================================================
  // ARTIKEL
  // ===========================================================
  static const List<ContentItem> articles = [
    ContentItem(
      id: 'art-anxiety',
      kind: ContentKind.article,
      title: 'Mengelola Kecemasan Saat Kuliah',
      category: 'Anxiety',
      minutes: 4,
      summary:
          'Cemas sebelum ujian atau presentasi itu wajar. Kenali kapan ia mulai mengganggu dan bagaimana menghadapinya.',
      sections: [
        ContentSection(
          heading: 'Wajar atau perlu diperhatikan?',
          text:
              'Kecemasan adalah respons tubuh terhadap ketidakpastian. Ia perlu diperhatikan bila intens, berlangsung lama, sulit dikendalikan, dan mengganggu aktivitas.',
        ),
        ContentSection(
          heading: 'Tanda yang sering muncul',
          bullets: [
            'Jantung berdebar, tangan dingin, napas pendek',
            'Pikiran terus membayangkan hal terburuk',
            'Sulit tidur dan sulit berkonsentrasi',
          ],
        ),
        ContentSection(
          heading: 'Langkah yang membantu',
          bullets: [
            'Latihan napas pelan dan grounding',
            'Fokus pada hal yang bisa dikendalikan',
            'Pecah persiapan menjadi langkah kecil',
            'Batasi kafein dan jaga jam tidur',
          ],
        ),
      ],
      tryNow: 'Tulis satu hal yang kamu khawatirkan, lalu satu langkah kecil yang bisa dilakukan hari ini.',
      source: 'WHO; American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'art-burnout',
      kind: ContentKind.article,
      title: 'Mengenali Burnout pada Mahasiswa',
      category: 'Burnout',
      minutes: 4,
      summary:
          'Burnout muncul dari tekanan berkepanjangan tanpa pemulihan. Kenali tandanya sebelum energimu habis.',
      sections: [
        ContentSection(
          heading: 'Apa itu burnout',
          text:
              'WHO menggambarkan burnout sebagai kelelahan akibat stres kronis yang tidak berhasil dikelola, ditandai energi terkuras, jarak mental atau sikap sinis, dan menurunnya rasa mampu.',
        ),
        ContentSection(
          heading: 'Tanda awal',
          bullets: [
            'Lelah terus meski sudah istirahat',
            'Kehilangan semangat pada kuliah',
            'Konsentrasi dan produktivitas menurun',
          ],
        ),
        ContentSection(
          heading: 'Pemulihan',
          bullets: [
            'Kurangi komitmen yang tidak mendesak',
            'Jadwalkan istirahat nyata, bukan sambil mengerjakan tugas',
            'Bicarakan bebanmu dengan teman, dosen, atau konselor',
          ],
        ),
      ],
      source: 'WHO (ICD-11); American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'art-overthinking',
      kind: ContentKind.article,
      title: 'Memutus Lingkaran Overthinking',
      category: 'Mindset',
      minutes: 3,
      summary:
          'Pikiran yang berputar-putar membuat lelah tanpa menghasilkan jawaban. Ada cara untuk menghentikannya.',
      sections: [
        ContentSection(
          text:
              'Overthinking bukan istilah diagnosis, tetapi menggambarkan pola memikirkan hal yang sama berulang-ulang, baik masa lalu maupun masa depan.',
        ),
        ContentSection(
          heading: 'Coba ini',
          bullets: [
            'Tulis isi pikiran, pisahkan yang bisa dan tidak bisa kamu kendalikan',
            'Tentukan satu langkah kecil, lalu lakukan',
            'Beri batas waktu khusus untuk khawatir, misalnya 15 menit',
            'Alihkan lewat gerak ringan atau latihan napas',
          ],
        ),
      ],
      tryNow: 'Setel timer 10 menit, tulis semua yang berputar di kepalamu, lalu tutup catatannya.',
      source: 'American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'art-produktif',
      kind: ContentKind.article,
      title: 'Produktif Tanpa Stres',
      category: 'Produktivitas',
      minutes: 3,
      summary:
          'Produktif bukan berarti bekerja tanpa henti, melainkan bekerja dengan ritme yang bisa dipertahankan.',
      sections: [
        ContentSection(
          heading: 'Prinsip sederhana',
          bullets: [
            'Tentukan 1–3 prioritas per hari',
            'Kerjakan yang berat saat energimu paling baik',
            'Sisipkan jeda sebelum lelah, bukan setelahnya',
            'Akhiri hari dengan menulis rencana besok',
          ],
        ),
        ContentSection(
          text:
              'Hari yang kurang sesuai rencana bukan kegagalan. Ia hanya informasi untuk menyesuaikan jadwal berikutnya.',
        ),
      ],
      source: 'American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'art-skripsi',
      kind: ContentKind.article,
      title: 'Bertahan Menghadapi Skripsi',
      category: 'Skripsi',
      minutes: 4,
      summary:
          'Revisi berulang, jadwal bimbingan, dan rasa tertinggal bisa menguras tenaga. Beberapa kebiasaan membantu menjaga langkah.',
      sections: [
        ContentSection(
          heading: 'Jaga ritme',
          bullets: [
            'Targetkan kemajuan kecil harian, misalnya satu halaman',
            'Catat hasil bimbingan segera setelah selesai',
            'Pisahkan jam menulis dan jam istirahat',
          ],
        ),
        ContentSection(
          heading: 'Jaga diri',
          bullets: [
            'Hindari membandingkan progresmu dengan teman',
            'Cari teman seperjuangan untuk saling menyemangati',
            'Bicarakan kendalamu dengan dosen pembimbing atau konselor',
          ],
        ),
      ],
      source: 'American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'art-pertemanan',
      kind: ContentKind.article,
      title: 'Membangun Pertemanan di Kampus',
      category: 'Relasi',
      minutes: 3,
      summary:
          'Merasa kesepian di tengah keramaian itu umum. Pertemanan biasanya tumbuh dari interaksi kecil yang berulang.',
      sections: [
        ContentSection(
          heading: 'Mulai dari yang kecil',
          bullets: [
            'Menyapa teman sekelas dan mengajak belajar bersama',
            'Ikut UKM atau komunitas sesuai minat',
            'Jaga kontak dengan keluarga dan teman lama',
          ],
        ),
        ContentSection(
          text:
              'Jika rasa sepi berlangsung lama dan membuatmu menarik diri, bicarakan dengan konselor atau orang yang kamu percaya.',
        ),
      ],
      source: 'WHO; American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'art-perfeksionis',
      kind: ContentKind.article,
      title: 'Perfeksionisme dan Rasa Tidak Cukup',
      category: 'Mindset',
      minutes: 3,
      summary:
          'Standar yang terlalu tinggi sering berujung pada penundaan dan rasa bersalah. Target yang realistis lebih berkelanjutan.',
      sections: [
        ContentSection(
          bullets: [
            'Bedakan antara berusaha baik dan menuntut sempurna',
            'Selesaikan dulu versi kasar, perbaiki kemudian',
            'Rayakan kemajuan, bukan hanya hasil akhir',
          ],
        ),
      ],
      tryNow: 'Pilih satu tugas dan targetkan "cukup baik", bukan sempurna.',
      source: 'American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'art-konselor',
      kind: ContentKind.article,
      title: 'Kapan Perlu Bicara dengan Konselor?',
      category: 'Bantuan',
      minutes: 3,
      summary:
          'Kamu tidak harus menunggu sampai parah. Berikut tanda bahwa bantuan profesional dapat membantu.',
      sections: [
        ContentSection(
          heading: 'Pertimbangkan bila',
          bullets: [
            'Perasaan sedih atau cemas berlangsung berminggu-minggu',
            'Tidur, makan, atau kuliah terganggu',
            'Kamu menarik diri dari orang-orang',
            'Kamu merasa tidak sanggup sendirian',
          ],
        ),
        ContentSection(
          heading: 'Jika terasa mendesak',
          text:
              'Hubungi orang terdekat atau Healing119 (119, ekstensi 8). Jika ada bahaya segera, datang ke IGD terdekat.',
        ),
      ],
      source: 'WHO; Kementerian Kesehatan RI',
    ),
    ContentItem(
      id: 'art-tidur',
      kind: ContentKind.article,
      title: 'Rutinitas Malam untuk Tidur Lebih Baik',
      category: 'Tidur',
      minutes: 3,
      time: 'malam',
      summary:
          'Tidur yang baik dimulai sebelum kamu berbaring. Rutinitas sederhana membantu tubuh bersiap.',
      sections: [
        ContentSection(
          bullets: [
            'Tentukan jam tidur dan jam bangun yang konsisten',
            'Redupkan lampu dan kurangi layar 30 menit sebelum tidur',
            'Hindari kafein di sore hari',
            'Tulis hal yang masih dipikirkan agar tidak terbawa ke tempat tidur',
          ],
        ),
      ],
      source: 'National Sleep Foundation',
    ),
    ContentItem(
      id: 'art-ujian',
      kind: ContentKind.article,
      title: 'Menghadapi Masa Ujian dengan Tenang',
      category: 'Produktivitas',
      minutes: 3,
      summary:
          'Persiapan yang dicicil dan tubuh yang terawat sering lebih berpengaruh daripada belajar semalam suntuk.',
      sections: [
        ContentSection(
          heading: 'Sebelum ujian',
          bullets: [
            'Buat jadwal belajar per hari dan per mata kuliah',
            'Tidur cukup, terutama malam sebelum ujian',
            'Latihan soal untuk mengurangi rasa asing',
          ],
        ),
        ContentSection(
          heading: 'Saat ujian',
          bullets: [
            'Tarik napas pelan sebelum mulai',
            'Kerjakan soal yang paling kamu kuasai dulu',
            'Jika blank, jeda sejenak lalu lanjut ke soal lain',
          ],
        ),
      ],
      source: 'American Psychological Association (APA)',
    ),
    ContentItem(
      id: 'art-mood',
      kind: ContentKind.article,
      title: 'Mood Naik-Turun: Wajar atau Perlu Waspada?',
      category: 'Emosi',
      minutes: 4,
      summary:
          'Perubahan suasana hati adalah hal manusiawi. Yang perlu diperhatikan adalah durasi dan dampaknya.',
      sections: [
        ContentSection(
          text:
              'Sedih, kesal, atau lelah setelah hari yang berat itu wajar. Perhatikan bila perasaan itu menetap hampir sepanjang hari selama sekitar dua minggu atau lebih, atau mengganggu aktivitas.',
        ),
        ContentSection(
          heading: 'Yang bisa membantu',
          bullets: [
            'Kenali dan beri nama perasaanmu',
            'Jaga tidur, makan, dan gerak ringan',
            'Ceritakan pada orang yang dipercaya',
          ],
        ),
        ContentSection(text: _edu),
      ],
      source: 'WHO; American Psychological Association (APA)',
    ),
  ];
}

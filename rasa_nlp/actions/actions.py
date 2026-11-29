# ============================================================
# ACTIONS.PY
# Chatbot Dukungan Mahasiswa (MindCare)
# Rasa 3.x
#
# MEKANISME RESPONS (ringkas):
#   - Berbasis ATURAN: pencocokan kata kunci -> konteks & emosi -> templat.
#   - TIDAK memakai API eksternal / LLM / model generatif.
#   - TIDAK ada data pengguna yang dikirim ke layanan luar dari file ini.
#   - random hanya dipakai memilih 1 dari 2 templat pada konteks "tugas".
#
# PERUBAHAN November 2026 (LAYANAN INFORMASI DALAM CHATBOT):
#   A. KNOWLEDGE_BASE: 9 topik kesehatan mental (pengertian, ciri-ciri,
#      penyebab, cara mengatasi, kapan perlu bantuan, sumber).
#   B. Action baru ActionProvideInformation untuk intent ask_* (mode
#      informasi) dengan pengaman krisis di awal.
#   C. Mode curhat (ActionContextualSupport) kini menambahkan blok
#      "Info singkat" + tombol saran di bawah respons empati.
#   D. Penanda tombol [[OPSI: a | b]] dibaca aplikasi Flutter.
#
# PERUBAHAN Oktober 2026 (setelah review pembimbing):
#   1. contains_any memakai batas awal kata (bug: "kerja" cocok dengan
#      "dikerjakan", "uas" dengan "luas", "soal" dengan "persoalan";
#      "pekerjaan kuliah" tidak lagi dihitung sebagai konteks pekerjaan).
#   2. Teks krisis tidak lagi di-hardcode; semua pengaman memanggil
#      response "utter_crisis_support" di domain.yml (satu sumber,
#      mudah divalidasi konselor).
#   3. Action baru: ActionDepressionSupport dan ActionSafeFallback
#      (pengaman kata kunci krisis sebelum respons umum / fallback).
#   4. Respons intent tanpa konteks kata kunci memakai utter_* di
#      domain.yml (sebelumnya utter_motivation dst. tidak pernah terpakai).
# ============================================================

from typing import Any, Text, Dict, List

import random
import re

from rasa_sdk import Action, Tracker
from rasa_sdk.executor import CollectingDispatcher
from rasa_sdk.events import SlotSet


# ============================================================
# HELPER FUNCTIONS
# ============================================================

def contains_any(text: str, keywords: List[str]) -> bool:
    """
    Mengecek apakah salah satu keyword muncul pada AWAL sebuah kata.

    Imbuhan di belakang kata tetap dikenali ("tugasnya" cocok dengan
    "tugas"), tetapi kata yang hanya mengandung keyword di tengah tidak
    cocok ("mengerjakan" tidak cocok dengan "kerja").
    """
    text = text.lower()

    for keyword in keywords:
        pattern = r"(?<![a-z0-9])" + re.escape(keyword.lower())
        if re.search(pattern, text):
            return True

    return False


def detect_context(message: str) -> List[str]:
    """
    Mendeteksi konteks atau masalah yang muncul dalam pesan mahasiswa.

    Satu pesan dapat memiliki beberapa konteks sekaligus.
    """

    text = message.lower()

    contexts = []

    # --------------------------------------------------------
    # TUGAS
    # --------------------------------------------------------

    tugas_keywords = [
        "tugas",
        "deadline",
        "dead line",
        "tugas menumpuk",
        "tugas banyak",
        "laporan",
        "pekerjaan kuliah",
        "pekerjaan kampus",
        "tugas kuliah",
        "tugas individu",
        "tugas kelompok",
    ]

    if contains_any(text, tugas_keywords):
        contexts.append("tugas")

    # --------------------------------------------------------
    # UJIAN
    # --------------------------------------------------------

    ujian_keywords = [
        "ujian",
        "uts",
        "uas",
        "kuis",
        "quiz",
        "ujian besok",
        "ujian minggu depan",
        "nilai ujian",
        "nilai",
        "soal",
        "tidak bisa menjawab",
    ]

    if contains_any(text, ujian_keywords):
        contexts.append("ujian")

    # --------------------------------------------------------
    # SKRIPSI
    # --------------------------------------------------------

    skripsi_keywords = [
        "skripsi",
        "proposal",
        "sempro",
        "seminar proposal",
        "sidang",
        "revisi",
        "dosen pembimbing",
        "bab 1",
        "bab 2",
        "bab 3",
        "bab i",
        "bab ii",
        "bab iii",
        "penelitian",
        "wisuda",
    ]

    if contains_any(text, skripsi_keywords):
        contexts.append("skripsi")

    # --------------------------------------------------------
    # ORGANISASI
    # --------------------------------------------------------

    organisasi_keywords = [
        "organisasi",
        "ukm",
        "bem",
        "hima",
        "kepanitiaan",
        "kepanitia",
        "acara kampus",
        "kegiatan kampus",
        "rapat organisasi",
        "anggota organisasi",
    ]

    if contains_any(text, organisasi_keywords):
        contexts.append("organisasi")

    # --------------------------------------------------------
    # PEKERJAAN
    # --------------------------------------------------------

    kerja_keywords = [
        "kerja",
        "bekerja",
        "part time",
        "part-time",
        "pekerjaan",
        "shift",
        "tempat kerja",
        "atasan",
        "karyawan",
        "job",
    ]

    # "pekerjaan kuliah/kampus" adalah tugas akademik, bukan pekerjaan
    text_kerja = text.replace("pekerjaan kuliah", " ").replace(
        "pekerjaan kampus", " "
    )

    if contains_any(text_kerja, kerja_keywords):
        contexts.append("kerja")

    # --------------------------------------------------------
    # KELUARGA
    # --------------------------------------------------------

    keluarga_keywords = [
        "keluarga",
        "orang tua",
        "ortu",
        "ayah",
        "ibu",
        "bapak",
        "mama",
        "papa",
        "kakak",
        "adik",
        "rumah",
        "keluarga saya",
        "masalah keluarga",
    ]

    if contains_any(text, keluarga_keywords):
        contexts.append("keluarga")

    # --------------------------------------------------------
    # TEMAN
    # --------------------------------------------------------

    teman_keywords = [
        "teman",
        "sahabat",
        "pertemanan",
        "circle",
        "lingkungan pertemanan",
        "teman kampus",
        "teman kuliah",
        "dijauhi",
        "bertengkar dengan teman",
    ]

    if contains_any(text, teman_keywords):
        contexts.append("teman")

    # --------------------------------------------------------
    # PRESENTASI
    # --------------------------------------------------------

    presentasi_keywords = [
        "presentasi",
        "presentasi kelas",
        "presentasi tugas",
        "berbicara di depan",
        "bicara di depan kelas",
        "public speaking",
        "berbicara di depan orang",
    ]

    if contains_any(text, presentasi_keywords):
        contexts.append("presentasi")

    # --------------------------------------------------------
    # OVERTHINKING
    # --------------------------------------------------------

    overthinking_keywords = [
        "overthinking",
        "terlalu banyak berpikir",
        "banyak pikiran",
        "pikiran saya penuh",
        "pikiran terus berjalan",
        "kepikiran",
        "memikirkan terus",
        "terus memikirkan",
        "pikiran tidak berhenti",
        "khawatir terus",
    ]

    if contains_any(text, overthinking_keywords):
        contexts.append("overthinking")

    # --------------------------------------------------------
    # KELELAHAN
    # --------------------------------------------------------

    lelah_keywords = [
        "lelah",
        "capek",
        "kelelahan",
        "sangat capek",
        "sangat lelah",
        "tidak punya tenaga",
        "kehabisan energi",
        "energi saya habis",
        "burnout",
        "jenuh",
        "terkuras",
    ]

    if contains_any(text, lelah_keywords):
        contexts.append("lelah")

    # --------------------------------------------------------
    # TIDUR
    # --------------------------------------------------------

    tidur_keywords = [
        "tidur",
        "sulit tidur",
        "susah tidur",
        "begadang",
        "kurang tidur",
        "tidur pagi",
        "tidur malam",
        "terbangun",
        "insomnia",
        "tidur berantakan",
    ]

    if contains_any(text, tidur_keywords):
        contexts.append("tidur")

    # --------------------------------------------------------
    # MOTIVASI
    # --------------------------------------------------------

    motivasi_keywords = [
        "motivasi",
        "tidak semangat",
        "nggak semangat",
        "tidak bersemangat",
        "gak semangat",
        "malas",
        "tidak punya semangat",
        "kehilangan semangat",
        "tidak ada semangat",
        "tidak ingin melakukan apa pun",
    ]

    if contains_any(text, motivasi_keywords):
        contexts.append("motivasi")

    # --------------------------------------------------------
    # PERCAYA DIRI
    # --------------------------------------------------------

    percaya_diri_keywords = [
        "tidak percaya diri",
        "nggak percaya diri",
        "gak percaya diri",
        "kurang percaya diri",
        "minder",
        "tidak yakin dengan diri",
        "tidak yakin dengan kemampuan",
        "meragukan diri",
        "merasa tidak mampu",
        "merasa bodoh",
        "tidak cukup baik",
    ]

    if contains_any(text, percaya_diri_keywords):
        contexts.append("percaya_diri")

    # --------------------------------------------------------
    # KESEPIAN
    # --------------------------------------------------------

    kesepian_keywords = [
        "kesepian",
        "sendirian",
        "merasa sendiri",
        "tidak punya teman",
        "tidak ada yang memahami",
        "tidak punya tempat cerita",
        "tidak punya tempat curhat",
        "tidak tahu harus cerita kepada siapa",
    ]

    if contains_any(text, kesepian_keywords):
        contexts.append("kesepian")

    return contexts


# ============================================================
# DETEKSI KONDISI EMOSIONAL
# ============================================================

def detect_emotional_state(message: str) -> List[str]:
    """
    Mendeteksi indikasi kondisi emosional berdasarkan bahasa
    yang digunakan mahasiswa.

    Ini bukan diagnosis medis.
    """

    text = message.lower()

    emotions = []

    # --------------------------------------------------------
    # CEMAS
    # --------------------------------------------------------

    anxiety_keywords = [
        "cemas",
        "khawatir",
        "takut",
        "gelisah",
        "panik",
        "deg-degan",
        "tegang",
        "tidak tenang",
        "was-was",
        "takut gagal",
    ]

    if contains_any(text, anxiety_keywords):
        emotions.append("cemas")

    # --------------------------------------------------------
    # SEDIH
    # --------------------------------------------------------

    sad_keywords = [
        "sedih",
        "menangis",
        "nangis",
        "kecewa",
        "hampa",
        "kosong",
        "murung",
        "tidak bahagia",
    ]

    if contains_any(text, sad_keywords):
        emotions.append("sedih")

    # --------------------------------------------------------
    # TERTEKAN
    # --------------------------------------------------------

    pressure_keywords = [
        "tertekan",
        "tekanan",
        "stres",
        "stress",
        "kewalahan",
        "terbebani",
        "beban",
        "semuanya berat",
        "terlalu berat",
    ]

    if contains_any(text, pressure_keywords):
        emotions.append("tertekan")

    # --------------------------------------------------------
    # BERSALAH
    # --------------------------------------------------------

    guilt_keywords = [
        "bersalah",
        "menyalahkan diri",
        "menyalahkan diri sendiri",
        "salah saya",
        "saya gagal",
        "merasa gagal",
        "kecewa dengan diri",
    ]

    if contains_any(text, guilt_keywords):
        emotions.append("bersalah")

    # --------------------------------------------------------
    # LELAH
    # --------------------------------------------------------

    tired_keywords = [
        "lelah",
        "capek",
        "kelelahan",
        "burnout",
        "jenuh",
        "tidak punya tenaga",
        "kehabisan energi",
    ]

    if contains_any(text, tired_keywords):
        emotions.append("lelah")

    # --------------------------------------------------------
    # PUTUS ASA
    # --------------------------------------------------------

    hopeless_keywords = [
        "putus asa",
        "tidak ada harapan",
        "tidak ada gunanya",
        "tidak sanggup lagi",
        "tidak kuat lagi",
        "ingin menyerah",
        "menyerah saja",
    ]

    if contains_any(text, hopeless_keywords):
        emotions.append("putus_asa")

    return emotions


# ============================================================
# DETEKSI KONDISI KRISIS
# ============================================================

def detect_crisis(message: str) -> bool:
    """
    Mendeteksi indikasi eksplisit mengenai keinginan bunuh diri
    atau menyakiti diri.

    Jika terdeteksi, chatbot tidak memberikan saran akademik biasa.
    """

    text = message.lower()

    crisis_keywords = [
        "ingin bunuh diri",
        "mau bunuh diri",
        "pengen bunuh diri",
        "akan bunuh diri",
        "berniat bunuh diri",
        "ingin mengakhiri hidup",
        "mau mengakhiri hidup",
        "pengen mengakhiri hidup",
        "ingin mati",
        "pengen mati",
        "mau mati",
        "lebih baik mati",
        "lebih baik saya mati",
        "lebih baik aku mati",
        "tidak ingin hidup",
        "tidak mau hidup",
        "tidak ingin melanjutkan hidup",
        "menyakiti diri",
        "menyakiti diri sendiri",
        "self harm",
        "self-harm",
        "melukai diri",
        "melukai diri sendiri",
        "melukai tubuh",
        "bunuh diri",
        "akhiri hidup",
        "mengakhiri nyawa",
        "mati saja",
        "mati aja",
        "nggak mau hidup",
        "gak mau hidup",
        "tidak pantas hidup",
        "menghilang selamanya",
        "pergi selamanya",
    ]

    return contains_any(text, crisis_keywords)


# ============================================================
# PENGAMAN KRISIS (satu sumber teks: utter_crisis_support di domain.yml)
# ============================================================

def send_crisis_response(dispatcher: CollectingDispatcher) -> List[Dict[Text, Any]]:
    """
    Mengirim respons krisis dari domain.yml dan menandai topik terakhir.
    Dipakai oleh semua action agar teks rujukan selalu sama.
    """
    dispatcher.utter_message(response="utter_crisis_support")

    return [SlotSet("last_topic", "krisis")]


# Intent yang, bila pesannya tidak mengandung kata kunci konteks apa pun,
# dijawab dengan templat bawaan pada domain.yml.
INTENT_TO_UTTER = {
    "motivation": "utter_motivation",
    "self_confidence": "utter_self_confidence",
    "loneliness": "utter_loneliness",
    "sleep_problem": "utter_sleep_problem",
    "ask_tips": "utter_ask_tips",
}


# ============================================================
# MEMBUAT DESKRIPSI KONTEKS
# ============================================================

def get_context_text(contexts: List[str]) -> str:

    context_map = {
        "tugas": "tugas kuliah dan deadline",
        "ujian": "ujian atau penilaian",
        "skripsi": "skripsi atau penelitian",
        "organisasi": "kegiatan organisasi",
        "kerja": "pekerjaan",
        "keluarga": "situasi keluarga",
        "teman": "hubungan dengan teman",
        "presentasi": "presentasi atau berbicara di depan orang",
        "overthinking": "pikiran yang terus berputar",
        "lelah": "kelelahan",
        "tidur": "pola tidur",
        "motivasi": "motivasi dan semangat",
        "percaya_diri": "kepercayaan diri",
        "kesepian": "rasa kesepian",
    }

    descriptions = []

    for context in contexts:
        if context in context_map:
            descriptions.append(context_map[context])

    if not descriptions:
        return "beberapa hal yang sedang kamu hadapi"

    if len(descriptions) == 1:
        return descriptions[0]

    if len(descriptions) == 2:
        return f"{descriptions[0]} dan {descriptions[1]}"

    return ", ".join(descriptions[:-1]) + ", serta " + descriptions[-1]


# ============================================================
# BASIS PENGETAHUAN (LAYANAN INFORMASI KESEHATAN MENTAL)
# ------------------------------------------------------------
# Dipakai oleh:
#   1. ActionProvideInformation  -> pertanyaan informasi (intent ask_*)
#   2. ActionContextualSupport   -> blok "Info singkat" di bawah
#                                   respons empati (mode curhat)
#
# CATATAN PENTING UNTUK PENELITI:
#   Isi di bawah adalah ringkasan edukatif umum. WAJIB dicocokkan
#   kembali dengan sumber yang dicantumkan (WHO, APA, Kemenkes, NSF)
#   dan sebaiknya divalidasi konselor/psikolog sebelum seminar.
#   Konten ini BUKAN diagnosis.
# ============================================================

KNOWLEDGE_BASE: Dict[str, Dict[str, Any]] = {

    "stres_akademik": {
        "nama": "stres akademik",
        "ringkas": (
            "Stres akademik adalah tekanan yang muncul ketika tuntutan "
            "kuliah (tugas, ujian, skripsi) terasa melebihi kemampuan "
            "atau waktu yang kamu miliki."
        ),
        "definisi": (
            "Stres adalah respons tubuh dan pikiran terhadap tuntutan atau "
            "tekanan. Pada mahasiswa, stres akademik muncul ketika tuntutan "
            "kuliah seperti tugas, ujian, deadline, atau skripsi terasa "
            "melebihi kemampuan atau waktu yang tersedia. Stres ringan dapat "
            "membantu kita termotivasi, tetapi stres yang berlangsung lama "
            "dapat mengganggu kesehatan dan proses belajar."
        ),
        "gejala": [
            "Fisik: sakit kepala, otot tegang, mudah lelah",
            "Emosi: mudah tersinggung, cemas, merasa kewalahan",
            "Perilaku: menunda-nunda, sulit fokus, pola makan atau tidur berubah",
        ],
        "penyebab": [
            "Tugas dan deadline yang menumpuk",
            "Tuntutan nilai dari diri sendiri atau keluarga",
            "Sulit membagi waktu antara kuliah, organisasi, dan pekerjaan",
            "Ketidakpastian skripsi atau revisi",
        ],
        "coping": [
            "Tulis semua tugas beserta deadline, lalu urutkan prioritasnya",
            "Pecah tugas besar menjadi langkah kecil yang konkret",
            "Sisipkan jeda singkat dan usahakan tidur cukup",
            "Ceritakan bebanmu kepada teman, keluarga, atau dosen pembimbing akademik",
        ],
        "kapan_bantuan": (
            "Pertimbangkan bicara dengan konselor atau psikolog jika stres "
            "berlangsung berminggu-minggu, mengganggu tidur dan makan, atau "
            "membuat kuliah dan hubungan sosialmu terganggu."
        ),
        "sumber": "WHO; American Psychological Association (APA)",
    },

    "kecemasan": {
        "nama": "kecemasan",
        "ringkas": (
            "Kecemasan adalah respons wajar terhadap ketidakpastian atau "
            "ancaman; ia menjadi masalah bila berlebihan dan mengganggu "
            "aktivitas sehari-hari."
        ),
        "definisi": (
            "Kecemasan (anxiety) adalah perasaan khawatir, takut, atau tegang "
            "terhadap sesuatu yang belum tentu terjadi. Sebagai respons "
            "sesaat, misalnya sebelum ujian atau presentasi, ini wajar. "
            "Kecemasan perlu diperhatikan bila intens, berlangsung lama, "
            "sulit dikendalikan, dan mengganggu aktivitas."
        ),
        "gejala": [
            "Fisik: jantung berdebar, berkeringat, tangan dingin, napas pendek",
            "Pikiran: khawatir berlebihan, sulit berkonsentrasi, membayangkan hal terburuk",
            "Perilaku: gelisah, menghindari situasi tertentu, sulit tidur",
        ],
        "penyebab": [
            "Tekanan akademik seperti ujian, presentasi, dan skripsi",
            "Takut gagal atau dinilai orang lain",
            "Kurang tidur dan kelelahan",
            "Ketidakpastian tentang masa depan atau karier",
        ],
        "coping": [
            "Latihan napas pelan: tarik napas 4 hitungan, tahan, lalu buang perlahan",
            "Teknik grounding 5-4-3-2-1: sebutkan 5 hal yang terlihat, 4 yang tersentuh, 3 yang terdengar, 2 yang tercium, 1 yang terasa",
            "Fokus pada hal yang bisa dikendalikan, lalu kerjakan satu langkah kecil",
            "Kurangi kafein dan jaga jam tidur",
        ],
        "kapan_bantuan": (
            "Cari bantuan profesional bila cemas muncul hampir setiap hari "
            "selama beberapa minggu, disertai serangan panik, atau membuatmu "
            "menghindari kuliah dan aktivitas penting."
        ),
        "sumber": "WHO; American Psychological Association (APA)",
    },

    "depresi": {
        "nama": "depresi",
        "ringkas": (
            "Depresi adalah gangguan suasana hati yang ditandai perasaan "
            "tertekan atau hilang minat dalam waktu lama; ini berbeda dari "
            "sedih biasa dan dapat ditangani."
        ),
        "definisi": (
            "Depresi adalah gangguan kesehatan mental yang umum, ditandai "
            "suasana hati yang tertekan atau hilangnya minat pada aktivitas "
            "hampir sepanjang hari, hampir setiap hari, dalam periode "
            "sedikitnya sekitar dua minggu. Depresi bukan kelemahan karakter "
            "dan dapat ditangani dengan bantuan yang tepat. Hanya tenaga "
            "profesional yang dapat mendiagnosis."
        ),
        "gejala": [
            "Perasaan sedih, hampa, atau putus asa yang menetap",
            "Hilang minat pada hal yang biasanya disukai",
            "Energi menurun, mudah lelah, sulit berkonsentrasi",
            "Perubahan pola tidur dan nafsu makan",
            "Merasa tidak berharga atau bersalah berlebihan",
        ],
        "penyebab": [
            "Kombinasi faktor biologis, psikologis, dan lingkungan",
            "Tekanan yang berkepanjangan (akademik, keluarga, finansial)",
            "Kehilangan, kesepian, atau pengalaman yang berat",
            "Riwayat depresi dalam keluarga",
        ],
        "coping": [
            "Ceritakan kondisimu kepada orang yang kamu percaya",
            "Jaga rutinitas dasar: tidur, makan, dan aktivitas ringan",
            "Lakukan satu kegiatan kecil yang masih memungkinkan hari ini",
            "Jangan menunggu parah untuk menemui konselor atau psikolog",
        ],
        "kapan_bantuan": (
            "Segera cari bantuan profesional bila gejala berlangsung lebih "
            "dari dua minggu atau mengganggu aktivitas. Jika muncul pikiran "
            "untuk menyakiti diri, hubungi orang terdekat dan layanan "
            "darurat atau Healing119 (119 ekstensi 8) saat itu juga."
        ),
        "sumber": "WHO; Kementerian Kesehatan RI; American Psychological Association (APA)",
    },

    "burnout": {
        "nama": "burnout",
        "ringkas": (
            "Burnout adalah kelelahan fisik dan mental akibat tekanan "
            "berkepanjangan yang tidak tertangani, disertai berkurangnya "
            "semangat dan rasa mampu."
        ),
        "definisi": (
            "Burnout adalah kondisi kelelahan akibat stres kronis yang tidak "
            "berhasil dikelola. WHO menggambarkannya melalui tiga dimensi: "
            "perasaan terkuras energi, jarak mental atau sikap sinis terhadap "
            "pekerjaan/aktivitas, dan menurunnya rasa efektif. Pada mahasiswa, "
            "burnout dapat muncul dari beban kuliah, organisasi, dan "
            "pekerjaan yang berjalan terus tanpa jeda."
        ),
        "gejala": [
            "Lelah terus-menerus meski sudah istirahat",
            "Kehilangan semangat atau merasa sinis terhadap kuliah",
            "Produktivitas dan konsentrasi menurun",
            "Mudah kesal atau merasa tidak berdaya",
        ],
        "penyebab": [
            "Beban kuliah, organisasi, dan kerja yang terlalu padat",
            "Kurangnya waktu istirahat dan pemulihan",
            "Tuntutan perfeksionis terhadap diri sendiri",
            "Merasa usaha tidak dihargai atau hasilnya tidak terlihat",
        ],
        "coping": [
            "Kurangi atau tunda komitmen yang tidak mendesak",
            "Jadwalkan waktu istirahat nyata, bukan sambil mengerjakan tugas",
            "Tetapkan batas jam belajar dan jam tidur",
            "Bicarakan beban dengan teman, dosen, atau konselor",
        ],
        "kapan_bantuan": (
            "Konsultasikan dengan konselor atau psikolog bila kelelahan "
            "berlangsung lama, mengganggu fungsi sehari-hari, atau disertai "
            "perasaan sedih yang mendalam."
        ),
        "sumber": "WHO (ICD-11); American Psychological Association (APA)",
    },

    "gangguan_tidur": {
        "nama": "gangguan tidur",
        "ringkas": (
            "Gangguan tidur seperti sulit tidur (insomnia) dapat memengaruhi "
            "konsentrasi, suasana hati, dan daya ingat, terutama pada "
            "mahasiswa."
        ),
        "definisi": (
            "Gangguan tidur adalah kondisi ketika kualitas, waktu, atau "
            "jumlah tidur terganggu. Insomnia adalah kesulitan memulai atau "
            "mempertahankan tidur meski ada kesempatan untuk tidur. Orang "
            "dewasa umumnya membutuhkan sekitar 7-9 jam tidur per malam "
            "(National Sleep Foundation)."
        ),
        "gejala": [
            "Sulit mulai tidur atau sering terbangun malam hari",
            "Bangun terlalu dini dan sulit tidur lagi",
            "Mengantuk, lelah, dan sulit fokus di siang hari",
            "Suasana hati lebih mudah berubah",
        ],
        "penyebab": [
            "Begadang untuk tugas atau jadwal yang tidak teratur",
            "Pikiran yang terus berputar karena stres atau cemas",
            "Penggunaan gawai menjelang tidur",
            "Konsumsi kafein terlalu sore",
        ],
        "coping": [
            "Tidur dan bangun di jam yang relatif sama setiap hari",
            "Kurangi layar HP dan kafein menjelang tidur",
            "Tulis hal yang masih dipikirkan agar tidak berputar di kepala",
            "Buat suasana kamar gelap, tenang, dan nyaman",
        ],
        "kapan_bantuan": (
            "Periksakan diri bila sulit tidur berlangsung lebih dari "
            "beberapa minggu, sangat mengganggu aktivitas, atau disertai "
            "rasa cemas dan sedih yang berat."
        ),
        "sumber": "National Sleep Foundation; WHO",
    },

    "overthinking": {
        "nama": "overthinking",
        "ringkas": (
            "Overthinking adalah kebiasaan memikirkan sesuatu berulang-ulang "
            "tanpa menemukan solusi, sehingga justru menambah lelah dan cemas."
        ),
        "definisi": (
            "Overthinking bukan istilah diagnosis, tetapi menggambarkan pola "
            "berpikir yang berputar-putar: mengulang kejadian lalu atau "
            "mengkhawatirkan masa depan tanpa menghasilkan langkah nyata. "
            "Dalam psikologi, pola ini berkaitan dengan ruminasi dan "
            "kekhawatiran berlebih, dan dapat memperburuk cemas serta "
            "gangguan tidur."
        ),
        "gejala": [
            "Memutar ulang percakapan atau kejadian berulang kali",
            "Sulit mengambil keputusan karena terlalu banyak kemungkinan",
            "Pikiran sulit berhenti saat ingin tidur",
            "Lelah mental padahal belum melakukan apa-apa",
        ],
        "penyebab": [
            "Takut salah atau dinilai orang lain",
            "Perfeksionisme dan ketidakpastian",
            "Stres dan kurang istirahat",
            "Kebiasaan mencari jawaban pasti untuk hal yang tidak bisa dikendalikan",
        ],
        "coping": [
            "Tulis isi pikiran, lalu pisahkan yang bisa dan tidak bisa kamu kendalikan",
            "Tentukan satu langkah kecil yang bisa dilakukan sekarang",
            "Beri batas waktu khusus untuk 'waktu khawatir' (misalnya 15 menit)",
            "Alihkan perhatian lewat aktivitas fisik ringan atau latihan napas",
        ],
        "kapan_bantuan": (
            "Bicarakan dengan konselor bila pikiran berulang itu terjadi "
            "hampir setiap hari, mengganggu tidur dan kuliah, atau sulit "
            "kamu hentikan sendiri."
        ),
        "sumber": "American Psychological Association (APA)",
    },

    "kesepian": {
        "nama": "kesepian",
        "ringkas": (
            "Kesepian adalah perasaan kurang terhubung secara sosial; ia "
            "bisa muncul meski kita dikelilingi banyak orang."
        ),
        "definisi": (
            "Kesepian adalah perasaan tidak nyaman akibat jarak antara "
            "hubungan sosial yang diinginkan dan yang dimiliki. Kesepian "
            "berbeda dari sekadar sendirian: seseorang bisa merasa kesepian "
            "di tengah keramaian, dan bisa nyaman saat sendiri. Mahasiswa "
            "perantau dan mahasiswa tingkat akhir cukup rentan mengalaminya."
        ),
        "gejala": [
            "Merasa tidak dipahami atau tidak punya tempat bercerita",
            "Menarik diri dari pergaulan",
            "Merasa hampa atau sedih saat sendirian",
            "Sulit memulai atau mempertahankan pertemanan",
        ],
        "penyebab": [
            "Pindah ke lingkungan baru atau jauh dari keluarga",
            "Kesulitan menemukan lingkar pertemanan yang cocok",
            "Kesibukan skripsi atau kerja yang mengurangi interaksi",
            "Pengalaman ditolak atau konflik dengan teman",
        ],
        "coping": [
            "Mulai dari interaksi kecil: menyapa, mengirim pesan, atau mengajak ngobrol",
            "Ikut kegiatan sesuai minat (UKM, komunitas, kelompok belajar)",
            "Jaga kontak dengan keluarga atau teman lama",
            "Ceritakan perasaanmu kepada satu orang yang kamu percaya",
        ],
        "kapan_bantuan": (
            "Pertimbangkan konselor bila kesepian berlangsung lama, disertai "
            "sedih yang dalam, atau membuatmu menghindari kuliah dan orang lain."
        ),
        "sumber": "WHO; American Psychological Association (APA)",
    },

    "percaya_diri": {
        "nama": "percaya diri",
        "ringkas": (
            "Percaya diri adalah keyakinan pada kemampuan diri; rasa kurang "
            "percaya diri bisa dilatih lewat langkah kecil dan penilaian "
            "diri yang lebih realistis."
        ),
        "definisi": (
            "Percaya diri adalah keyakinan terhadap kemampuan diri untuk "
            "menghadapi tugas atau situasi tertentu. Rasa kurang percaya "
            "diri sering muncul karena membandingkan diri dengan orang lain, "
            "takut gagal, atau pengalaman negatif sebelumnya, dan bukan "
            "bukti bahwa seseorang tidak mampu."
        ),
        "gejala": [
            "Sering meragukan kemampuan sendiri",
            "Takut berpendapat atau tampil di depan orang lain",
            "Membandingkan diri secara terus-menerus",
            "Merasa hasil baik hanya kebetulan",
        ],
        "penyebab": [
            "Perbandingan dengan pencapaian orang lain (termasuk di media sosial)",
            "Pengalaman gagal atau dikritik",
            "Standar terhadap diri sendiri yang terlalu tinggi",
            "Kurangnya pengalaman dan latihan",
        ],
        "coping": [
            "Catat hal-hal yang sudah berhasil kamu lakukan, sekecil apa pun",
            "Tetapkan target kecil dan bertahap",
            "Latih keterampilan yang kamu takutkan sedikit demi sedikit",
            "Ganti kritik pada diri dengan kalimat yang lebih seimbang dan realistis",
        ],
        "kapan_bantuan": (
            "Bicarakan dengan konselor jika rasa tidak percaya diri sangat "
            "mengganggu kuliah, relasi, atau disertai perasaan tidak berharga "
            "yang menetap."
        ),
        "sumber": "American Psychological Association (APA)",
    },

    "motivasi": {
        "nama": "motivasi belajar",
        "ringkas": (
            "Motivasi belajar bisa naik turun; menurunnya semangat sering "
            "berkaitan dengan lelah, tekanan, atau target yang terasa terlalu besar."
        ),
        "definisi": (
            "Motivasi belajar adalah dorongan untuk memulai dan "
            "mempertahankan kegiatan belajar. Wajar bila motivasi naik "
            "turun. Penurunan motivasi yang lama bisa berkaitan dengan "
            "kelelahan, stres, kurang tidur, atau suasana hati yang menurun, "
            "sehingga perlu dilihat penyebabnya, bukan hanya dipaksa."
        ),
        "gejala": [
            "Menunda-nunda dan sulit memulai",
            "Kehilangan minat pada kuliah",
            "Merasa semua usaha sia-sia",
            "Mudah teralihkan dan cepat bosan",
        ],
        "penyebab": [
            "Kelelahan atau burnout",
            "Target yang terlalu besar dan tidak jelas",
            "Kurang tidur dan pola hidup tidak teratur",
            "Ragu terhadap tujuan atau jurusan",
        ],
        "coping": [
            "Pecah target menjadi langkah 10-15 menit",
            "Kerjakan bagian paling mudah dulu untuk membangun momentum",
            "Beri hadiah kecil setelah menyelesaikan tugas",
            "Belajar bersama teman atau di tempat yang tenang",
        ],
        "kapan_bantuan": (
            "Konsultasikan dengan konselor bila hilangnya semangat "
            "berlangsung berminggu-minggu dan disertai rasa sedih atau "
            "hampa yang mengganggu aktivitas."
        ),
        "sumber": "American Psychological Association (APA)",
    },
}

# Kata kunci -> topik (dipakai bila entity "topic" tidak terdeteksi)
TOPIC_KEYWORDS: Dict[str, List[str]] = {
    "stres_akademik": ["stres", "stress", "tertekan", "tekanan kuliah"],
    "kecemasan": ["cemas", "kecemasan", "anxiety", "anxious", "gelisah", "khawatir"],
    "depresi": ["depresi", "depression"],
    "burnout": ["burnout", "burn out", "kelelahan akademik"],
    "gangguan_tidur": ["insomnia", "sulit tidur", "susah tidur", "gangguan tidur",
                       "begadang", "pola tidur"],
    "overthinking": ["overthinking", "over thinking", "terlalu banyak berpikir", "ruminasi"],
    "kesepian": ["kesepian", "loneliness", "merasa sendiri"],
    "percaya_diri": ["percaya diri", "minder", "insecure", "imposter"],
    "motivasi": ["motivasi", "semangat belajar", "malas belajar"],
}

SECTION_TITLE = {
    "definisi": "Pengertian",
    "gejala": "Ciri-ciri umum",
    "penyebab": "Penyebab yang sering dialami mahasiswa",
    "coping": "Langkah yang bisa dicoba",
    "kapan_bantuan": "Kapan perlu bantuan profesional",
}

INTENT_TO_SECTIONS = {
    "ask_definition": ["definisi", "gejala"],
    "ask_symptoms": ["gejala"],
    "ask_causes": ["penyebab"],
    "ask_coping": ["coping", "kapan_bantuan"],
    "ask_when_help": ["kapan_bantuan"],
}

# Konteks / emosi / intent -> topik KB untuk "Info singkat" pada mode curhat
CONTEXT_PRIORITY = [
    ("tidur", "gangguan_tidur"),
    ("lelah", "burnout"),
    ("kesepian", "kesepian"),
    ("percaya_diri", "percaya_diri"),
    ("motivasi", "motivasi"),
    ("overthinking", "overthinking"),
]
INTENT_TO_TOPIC = {
    "anxiety": "kecemasan",
    "stress_academic": "stres_akademik",
    "sleep_problem": "gangguan_tidur",
    "loneliness": "kesepian",
    "self_confidence": "percaya_diri",
    "motivation": "motivasi",
}

CAMPUS_SERVICE_TEXT = (
    "**Layanan dukungan kesehatan mental yang bisa kamu hubungi**\n\n"
    "• Konselor kampus UNM: buka menu \"Bantuan Konselor\" di aplikasi ini "
    "untuk melihat kontak yang tersedia.\n"
    "• Healing119 (Kementerian Kesehatan): telepon 119 lalu pilih ekstensi 8.\n"
    "• Psikolog atau puskesmas/rumah sakit terdekat bila kamu membutuhkan "
    "pemeriksaan lebih lanjut.\n"
    "• Jika ada bahaya yang terasa segera, hubungi layanan darurat atau "
    "datang ke IGD terdekat.\n\n"
    "Kamu juga boleh bercerita di sini dulu. Aku chatbot dan tidak "
    "menggantikan bantuan profesional."
)


# ------------------------------------------------------------
# Helper: format pesan, opsi (tombol), dan pemilihan topik
# ------------------------------------------------------------

def with_options(text: str, options: List[str]) -> str:
    """Menambahkan baris penanda tombol opsi di akhir pesan.

    Format: [[OPSI: a | b | c]]  (dibaca dan dibuang oleh aplikasi
    Flutter, lalu ditampilkan sebagai tombol saran). Bila middleware
    atau klien lain tidak mengenalinya, teks utama tetap utuh.
    """
    opts = [o for o in options if o][:4]
    if not opts:
        return text
    return text + "\n\n[[OPSI: " + " | ".join(opts) + "]]"


def topic_options(topic: str) -> List[str]:
    nama = KNOWLEDGE_BASE[topic]["nama"]
    return [
        f"Apa saja ciri-ciri {nama}?",
        f"Apa penyebab {nama}?",
        f"Cara mengatasi {nama}",
        f"Kapan perlu bantuan untuk {nama}?",
    ]


def default_menu_options() -> List[str]:
    return [
        "Apa itu stres akademik?",
        "Apa itu kecemasan?",
        "Apa itu burnout?",
        "Layanan konseling kampus",
    ]


def resolve_topic(tracker: Tracker, use_slot: bool = True) -> Any:
    """Menentukan topik: entity -> kata kunci -> slot sebelumnya."""
    message = tracker.latest_message.get("text", "") or ""

    for ent in tracker.latest_message.get("entities", []) or []:
        if ent.get("entity") == "topic" and ent.get("value") in KNOWLEDGE_BASE:
            return ent["value"]

    for topic, words in TOPIC_KEYWORDS.items():
        if contains_any(message, words):
            return topic

    if use_slot:
        slot = tracker.get_slot("last_topic_info")
        if slot in KNOWLEDGE_BASE:
            return slot
    return None


def _section_lines(kb: Dict[str, Any], key: str) -> str:
    value = kb[key]
    body = value if isinstance(value, str) else "\n".join(f"• {x}" for x in value)
    return f"**{SECTION_TITLE[key]}**\n{body}"


def build_info_message(topic: str, intent: str) -> str:
    kb = KNOWLEDGE_BASE[topic]
    sections = INTENT_TO_SECTIONS.get(intent, ["definisi", "gejala", "coping"])

    parts = [f"**Informasi: {kb['nama'].capitalize()}**"]
    parts += [_section_lines(kb, s) for s in sections]
    parts.append(f"_Sumber: {kb['sumber']}_")
    parts.append(
        "Informasi ini bersifat edukatif dan bukan diagnosis. Kalau kamu "
        "sedang mengalaminya, ceritakan saja, aku siap mendengarkan."
    )
    return with_options("\n\n".join(parts), topic_options(topic))


def pick_info_topic(contexts: List[str], emotions: List[str], intent: str) -> Any:
    for ctx, topic in CONTEXT_PRIORITY:
        if ctx in contexts:
            return topic
    if "cemas" in emotions or "presentasi" in contexts:
        return "kecemasan"
    if intent in INTENT_TO_TOPIC:
        return INTENT_TO_TOPIC[intent]
    if any(c in contexts for c in ("tugas", "ujian", "skripsi")):
        return "stres_akademik"
    return None


def build_info_snippet(topic: str) -> str:
    kb = KNOWLEDGE_BASE[topic]
    return (
        f"💡 **Info singkat: {kb['nama'].capitalize()}**\n"
        f"{kb['ringkas']}\n"
        f"Salah satu langkah yang bisa dicoba: {kb['coping'][0][0].lower()}"
        f"{kb['coping'][0][1:]}.\n"
        f"_Sumber: {kb['sumber']}_"
    )


def template_text(domain: Dict[Text, Any], name: str) -> Any:
    """Mengambil satu teks templat dari domain.yml (responses)."""
    options = (domain or {}).get("responses", {}).get(name)
    if not options:
        return None
    return random.choice(options).get("text")


def send_with_info(
    dispatcher: CollectingDispatcher,
    text: str,
    contexts: List[str],
    emotions: List[str],
    intent: str,
) -> None:
    """Mengirim respons empati + blok informasi singkat (satu pesan)."""
    topic = pick_info_topic(contexts, emotions, intent)
    if topic:
        text = text.strip() + "\n\n" + build_info_snippet(topic)
        text = with_options(text, topic_options(topic))
    dispatcher.utter_message(text=text)


# ============================================================
# ACTION UTAMA
# ============================================================

class ActionContextualSupport(Action):

    def name(self) -> Text:
        return "action_contextual_support"

    def run(
        self,
        dispatcher: CollectingDispatcher,
        tracker: Tracker,
        domain: Dict[Text, Any],
    ) -> List[Dict[Text, Any]]:

        message = tracker.latest_message.get("text", "")

        if not message:
            dispatcher.utter_message(
                text=(
                    "Aku di sini untuk mendengarkan. "
                    "Ceritakan saja apa yang sedang kamu alami, "
                    "pelan-pelan juga tidak apa-apa."
                )
            )

            return []

        message = message.strip()

        # ----------------------------------------------------
        # CEK KRISIS TERLEBIH DAHULU
        # ----------------------------------------------------

        if detect_crisis(message):

            return send_crisis_response(dispatcher)

        # ----------------------------------------------------
        # DETEKSI INTENT
        # ----------------------------------------------------

        intent = tracker.latest_message.get("intent", {}).get(
            "name",
            ""
        )

        # ----------------------------------------------------
        # PESAN AMBIGU: tanyakan klarifikasi, jangan berasumsi
        # Pengaman krisis sudah dijalankan sebelum cabang ini.
        # ----------------------------------------------------

        # ----------------------------------------------------
        # PERTANYAAN "CARA/TIPS" YANG MENYEBUT TOPIK -> LAYANAN INFORMASI
        # ----------------------------------------------------

        if intent == "ask_tips":
            info_topic = resolve_topic(tracker, use_slot=False)

            if info_topic:
                return deliver_info(dispatcher, info_topic, "ask_coping")

        if intent == "ambiguous_distress":
            dispatcher.utter_message(response="utter_ambiguous_clarification")
            return [SlotSet("last_topic", "ambiguous_distress")]

        # ----------------------------------------------------
        # DETEKSI KONTEKS
        # ----------------------------------------------------

        contexts = detect_context(message)

        # ----------------------------------------------------
        # DETEKSI EMOSI
        # ----------------------------------------------------

        emotions = detect_emotional_state(message)

        # ----------------------------------------------------
        # SIMPAN TOPIK UTAMA KE SLOT
        # ----------------------------------------------------

        last_topic = contexts[0] if contexts else intent

        # ----------------------------------------------------
        # JIKA BANYAK KONTEKS
        # ----------------------------------------------------

        if len(contexts) >= 3:

            response = self._multi_context_response(
                message,
                contexts,
                emotions
            )

            send_with_info(dispatcher, response, contexts, emotions, intent)

            return [
                SlotSet("last_topic", last_topic)
            ]

        # ----------------------------------------------------
        # CERITA PANJANG / EMOSI KOMPLEKS
        # ----------------------------------------------------

        word_count = len(message.split())

        if word_count >= 40 or len(emotions) >= 2:

            response = self._complex_story_response(
                message,
                contexts,
                emotions
            )

            send_with_info(dispatcher, response, contexts, emotions, intent)

            return [
                SlotSet("last_topic", last_topic)
            ]

        # ----------------------------------------------------
        # TANPA KATA KUNCI KONTEKS -> TEMPLAT BAWAAN INTENT (domain.yml)
        # ----------------------------------------------------

        if not contexts and intent in INTENT_TO_UTTER:

            base_text = template_text(domain, INTENT_TO_UTTER[intent])

            if base_text:
                send_with_info(
                    dispatcher, base_text, contexts, emotions, intent
                )
            else:
                dispatcher.utter_message(
                    response=INTENT_TO_UTTER[intent]
                )

            return [
                SlotSet("last_topic", last_topic)
            ]

        # ----------------------------------------------------
        # SATU KONTEKS
        # ----------------------------------------------------

        response = self._single_context_response(
            contexts,
            emotions,
            message
        )

        send_with_info(dispatcher, response, contexts, emotions, intent)

        return [
            SlotSet("last_topic", last_topic)
        ]

    # ========================================================
    # RESPONS UNTUK BANYAK MASALAH
    # ========================================================

    def _multi_context_response(
        self,
        message: str,
        contexts: List[str],
        emotions: List[str],
    ) -> str:

        context_text = get_context_text(contexts)

        emotion_text = self._emotion_sentence(emotions)

        return (
            f"Aku menangkap bahwa akhir-akhir ini kamu sedang menghadapi "
            f"beberapa hal sekaligus, terutama {context_text}. "
            f"Kalau beberapa tekanan datang dalam waktu yang berdekatan, "
            f"wajar kalau semuanya terasa bercampur dan sulit menentukan "
            f"mana yang harus diselesaikan lebih dulu.\n\n"

            f"{emotion_text}\n\n"

            "Daripada memaksa diri menyelesaikan semuanya sekaligus, "
            "coba kita pisahkan masalahnya menjadi beberapa bagian. "
            "Pertama, lihat mana yang memiliki deadline paling dekat atau "
            "dampak paling besar jika tidak segera ditangani. "
            "Kedua, tentukan satu pekerjaan kecil yang realistis untuk "
            "dikerjakan sekarang. Tidak perlu langsung menyelesaikan "
            "semuanya. Ketiga, sisakan ruang untuk makan, minum, "
            "beristirahat, dan tidur karena tubuh dan pikiran yang terlalu "
            "lelah biasanya membuat masalah terasa semakin besar.\n\n"

            "Kamu juga tidak perlu menjadikan keadaan orang lain sebagai "
            "ukuran untuk menilai dirimu sendiri. Setiap mahasiswa memiliki "
            "beban, kondisi, dan kecepatan yang berbeda.\n\n"

            "Kalau kamu mau, kita bisa mengurai semuanya satu per satu. "
            "Dari semua yang sedang kamu hadapi sekarang, "
            "mana yang paling membuat kamu tertekan atau paling mendesak?"
        )

    # ========================================================
    # RESPONS CERITA KOMPLEKS
    # ========================================================

    def _complex_story_response(
        self,
        message: str,
        contexts: List[str],
        emotions: List[str],
    ) -> str:

        context_text = get_context_text(contexts)

        emotion_text = self._emotion_sentence(emotions)

        if contexts:

            context_intro = (
                f"Dari ceritamu, aku melihat bahwa ada beberapa hal yang "
                f"saling berkaitan, terutama {context_text}."
            )

        else:

            context_intro = (
                "Dari ceritamu, terlihat bahwa kamu sedang membawa cukup "
                "banyak beban dalam pikiran."
            )

        return (
            f"Terima kasih sudah menceritakannya dengan cukup lengkap. "
            f"{context_intro} "
            "Ketika beberapa persoalan muncul bersamaan, seseorang bisa "
            "merasa bingung, lelah, cemas, bahkan kesulitan menentukan "
            "harus mulai dari mana.\n\n"

            f"{emotion_text}\n\n"

            "Aku tidak ingin langsung mengatakan bahwa kamu hanya perlu "
            "\"lebih semangat\" atau \"jangan terlalu banyak berpikir\", "
            "karena dari ceritamu masalahnya memang cukup banyak dan "
            "saling berhubungan. Yang lebih membantu mungkin adalah "
            "mengurangi beban itu sedikit demi sedikit.\n\n"

            "Untuk sekarang, coba pilih tiga kategori sederhana: "
            "\"harus ditangani sekarang\", \"penting tetapi masih bisa "
            "ditunda\", dan \"belum perlu dipikirkan hari ini\". "
            "Masukkan setiap masalahmu ke salah satu kategori tersebut. "
            "Setelah itu, pilih hanya satu hal dari kategori pertama "
            "dan kerjakan dalam langkah yang sangat kecil.\n\n"

            "Misalnya, kalau tugas terasa terlalu besar, targetnya tidak "
            "harus langsung menyelesaikan tugas. Kamu bisa mulai dengan "
            "membuka dokumen, membaca instruksi, membuat tiga poin, atau "
            "mengerjakan bagian pertama selama beberapa menit.\n\n"

            "Dan kalau hari ini kemampuanmu hanya cukup untuk melakukan "
            "satu langkah kecil, itu tetap merupakan langkah. Kamu tidak "
            "harus membereskan seluruh hidupmu dalam satu hari.\n\n"

            "Kalau kamu ingin melanjutkan cerita, aku bisa membantumu "
            "mengurai masalah tersebut satu per satu. "
            "Menurutmu, bagian mana yang paling berat saat ini?"
        )

    # ========================================================
    # KALIMAT EMOSI
    # ========================================================

    def _emotion_sentence(
        self,
        emotions: List[str]
    ) -> str:

        if not emotions:

            return (
                "Aku juga bisa memahami bahwa situasi seperti ini dapat "
                "membuat pikiran terasa penuh, terutama ketika kamu belum "
                "menemukan cara yang pas untuk mengatasinya."
            )

        sentences = []

        if "cemas" in emotions:

            sentences.append(
                "Ada tanda bahwa kamu sedang membawa cukup banyak kekhawatiran "
                "dan kecemasan tentang apa yang akan terjadi."
            )

        if "sedih" in emotions:

            sentences.append(
                "Kamu juga terdengar sedang merasa sedih dan cukup terkuras "
                "secara emosional."
            )

        if "tertekan" in emotions:

            sentences.append(
                "Tekanan yang kamu rasakan juga terlihat cukup besar."
            )

        if "bersalah" in emotions:

            sentences.append(
                "Aku juga menangkap adanya rasa bersalah atau kecenderungan "
                "untuk menyalahkan diri sendiri."
            )

        if "lelah" in emotions:

            sentences.append(
                "Kelelahan yang kamu rasakan juga layak diperhatikan, "
                "bukan sekadar dianggap sebagai kurangnya kemauan."
            )

        if "putus_asa" in emotions:

            sentences.append(
                "Ada bagian dari ceritamu yang terdengar sangat berat dan "
                "membuatmu merasa kehilangan harapan."
            )

        return " ".join(sentences)

    # ========================================================
    # RESPONS SATU KONTEKS
    # ========================================================

    def _single_context_response(
        self,
        contexts: List[str],
        emotions: List[str],
        message: str,
    ) -> str:

        # ----------------------------------------------------
        # TUGAS
        # ----------------------------------------------------

        if "tugas" in contexts:

            responses = [

                (
                    "Kalau tugas sudah menumpuk, wajar kalau kamu merasa "
                    "bingung bahkan sebelum mulai mengerjakannya. "
                    "Coba jangan melihat semua tugas sebagai satu beban besar. "
                    "Tuliskan dulu semua tugas beserta deadline-nya, "
                    "kemudian pilih satu yang paling dekat atau paling "
                    "membutuhkan waktu.\n\n"
                    
                    "Setelah itu, pecah tugas tersebut menjadi bagian kecil. "
                    "Target awalnya tidak harus selesai. Bisa cukup membuka "
                    "materi, membuat kerangka, atau mengerjakan satu bagian. "
                    "Kadang langkah pertama memang yang paling berat."
                ),

                (
                    "Aku paham kenapa tugas yang menumpuk bisa membuatmu "
                    "merasa tertekan. Ketika semuanya terlihat harus "
                    "diselesaikan sekaligus, otak justru bisa merasa kewalahan.\n\n"
                    
                    "Coba buat daftar singkat: mana yang harus selesai hari ini, "
                    "mana yang bisa dikerjakan besok, dan mana yang masih "
                    "punya waktu. Setelah itu pilih satu pekerjaan kecil "
                    "dan fokus pada pekerjaan tersebut tanpa memikirkan "
                    "semua tugas lainnya terlebih dahulu."
                ),
            ]

            return random.choice(responses)

        # ----------------------------------------------------
        # UJIAN
        # ----------------------------------------------------

        if "ujian" in contexts:

            return (
                "Rasa cemas menjelang ujian cukup bisa dimengerti, terutama "
                "kalau kamu merasa persiapannya belum cukup. Daripada terus "
                "memikirkan kemungkinan mendapatkan nilai buruk, coba "
                "alihkan perhatian ke hal yang masih bisa kamu kendalikan.\n\n"

                "Pilih materi yang paling penting, buat daftar topik yang "
                "perlu dipelajari, lalu mulai dari satu topik. Kamu juga "
                "bisa menggunakan latihan soal untuk mengetahui bagian "
                "mana yang belum kamu pahami.\n\n"

                "Tidak perlu menunggu sampai merasa benar-benar siap untuk "
                "mulai belajar. Persiapan sedikit demi sedikit tetap lebih "
                "berguna daripada terus memikirkan kemungkinan gagal."
            )

        # ----------------------------------------------------
        # SKRIPSI
        # ----------------------------------------------------

        if "skripsi" in contexts:

            return (
                "Skripsi memang bisa terasa berat karena bukan hanya soal "
                "mengerjakan tugas, tetapi juga membutuhkan keputusan, "
                "revisi, membaca banyak materi, dan menghadapi ketidakpastian. "
                "Kalau semuanya dipikirkan sekaligus, wajar kalau kamu "
                "merasa buntu.\n\n"

                "Coba kecilkan targetnya. Jangan mulai dengan target "
                "\"harus menyelesaikan skripsi\", tetapi misalnya "
                "\"hari ini mencari dua referensi\", "
                "\"menyelesaikan satu paragraf\", atau "
                "\"memperbaiki satu bagian hasil revisi\".\n\n"

                "Kalau ada revisi dari dosen, kerjakan satu poin revisi "
                "terlebih dahulu sebelum berpindah ke poin berikutnya. "
                "Kemajuan kecil tetap merupakan kemajuan."
            )

        # ----------------------------------------------------
        # PRESENTASI
        # ----------------------------------------------------

        if "presentasi" in contexts:

            return (
                "Kalau kamu gugup menghadapi presentasi, kamu tidak harus "
                "menghilangkan rasa gugup itu sepenuhnya. Target yang lebih "
                "realistis adalah tetap bisa menyampaikan materi meskipun "
                "ada rasa tegang.\n\n"

                "Coba siapkan tiga hal utama yang benar-benar ingin kamu "
                "sampaikan. Latih pembukaan dan penutupnya beberapa kali, "
                "karena dua bagian tersebut sering membantu membuat "
                "presentasi terasa lebih terarah.\n\n"

                "Sebelum mulai, tarik napas perlahan dan beri dirimu "
                "beberapa detik untuk melihat materi. Kamu tidak harus "
                "terlihat sempurna di depan orang lain."
            )

        # ----------------------------------------------------
        # ORGANISASI / KERJA
        # ----------------------------------------------------

        if "organisasi" in contexts or "kerja" in contexts:

            return (
                "Menjalani kuliah sambil memiliki tanggung jawab organisasi "
                "atau pekerjaan memang bisa membuat waktu dan energi terasa "
                "terbagi. Kalau semua kegiatan memiliki tuntutan masing-masing, "
                "kamu mungkin merasa harus selalu siap untuk semuanya.\n\n"

                "Coba lihat kembali mana tanggung jawab yang benar-benar "
                "harus kamu selesaikan sendiri dan mana yang bisa dibagi "
                "atau dikomunikasikan kepada orang lain. Menentukan batas "
                "bukan berarti kamu tidak bertanggung jawab.\n\n"

                "Kalau jadwal sudah terlalu penuh, mungkin ada baiknya "
                "menentukan prioritas sementara agar kuliah, pekerjaan, "
                "dan kebutuhan pribadi tetap memiliki ruang."
            )

        # ----------------------------------------------------
        # KELUARGA
        # ----------------------------------------------------

        if "keluarga" in contexts:

            return (
                "Masalah keluarga bisa terasa lebih berat karena biasanya "
                "kita tidak bisa begitu saja memisahkan masalah tersebut "
                "dari kehidupan kuliah. Kalau pikiranmu terus terbawa oleh "
                "situasi di rumah, wajar kalau konsentrasi dan energi ikut "
                "terpengaruh.\n\n"

                "Coba bedakan hal yang memang berada dalam kendalimu "
                "dengan hal yang berada di luar kendalimu. Kamu tidak harus "
                "menyelesaikan semua persoalan keluarga sendirian.\n\n"

                "Kalau ada orang yang cukup kamu percaya, berbicara dengan "
                "mereka mungkin bisa membuat beban terasa sedikit lebih ringan."
            )

        # ----------------------------------------------------
        # TEMAN
        # ----------------------------------------------------

        if "teman" in contexts or "kesepian" in contexts:

            return (
                "Merasa sendirian atau tidak memiliki tempat yang nyaman "
                "untuk bercerita bisa membuat masalah terasa jauh lebih berat. "
                "Perasaan tersebut tidak berarti kamu lemah atau gagal "
                "bersosialisasi.\n\n"

                "Kalau belum siap menceritakan semuanya kepada seseorang, "
                "kamu bisa memulainya dari hal kecil. Misalnya menghubungi "
                "satu teman yang cukup dipercaya dan mengatakan bahwa kamu "
                "sedang membutuhkan seseorang untuk mendengarkan.\n\n"

                "Kamu tidak harus langsung menceritakan semua masalah. "
                "Memiliki satu percakapan yang aman pun sudah bisa menjadi "
                "awal yang baik."
            )

        # ----------------------------------------------------
        # OVERTHINKING
        # ----------------------------------------------------

        if "overthinking" in contexts:

            return (
                "Kalau pikiran terus berputar, mencoba memaksanya berhenti "
                "seketika justru kadang membuatnya semakin kuat. Kamu bisa "
                "mencoba menuliskan apa yang sedang dipikirkan lalu "
                "memisahkan antara hal yang bisa kamu kendalikan dan "
                "hal yang belum bisa kamu kendalikan.\n\n"

                "Untuk hal yang bisa dikendalikan, tentukan satu tindakan "
                "kecil. Untuk hal yang belum bisa dikendalikan, beri dirimu "
                "izin untuk tidak menyelesaikannya sekarang.\n\n"

                "Kalau pikiran muncul saat akan tidur, kamu juga bisa "
                "menuliskan kekhawatiran tersebut terlebih dahulu agar "
                "tidak harus terus mengingatnya di kepala."
            )

        # ----------------------------------------------------
        # TIDUR
        # ----------------------------------------------------

        if "tidur" in contexts:

            return (
                "Kalau pola tidurmu mulai berantakan, tubuh dan pikiran "
                "bisa menjadi lebih sulit berkonsentrasi sehingga tugas "
                "atau masalah terasa semakin berat.\n\n"

                "Kalau memungkinkan, coba mulai dengan perubahan kecil. "
                "Misalnya menentukan waktu tidur yang lebih konsisten, "
                "mengurangi penggunaan perangkat sebelum tidur, dan "
                "menghindari membawa pekerjaan kuliah ke tempat tidur.\n\n"

                "Kalau sulit tidur terus berlangsung atau sangat mengganggu "
                "aktivitas sehari-hari, pertimbangkan untuk membicarakannya "
                "dengan tenaga kesehatan."
            )

        # ----------------------------------------------------
        # MOTIVASI
        # ----------------------------------------------------

        if "motivasi" in contexts:

            return (
                "Kehilangan motivasi tidak selalu berarti kamu malas. "
                "Kadang seseorang kehilangan semangat karena terlalu lelah, "
                "terlalu banyak tekanan, atau terlalu lama memaksakan diri.\n\n"

                "Daripada menunggu motivasi datang terlebih dahulu, coba "
                "mulai dari aktivitas yang sangat kecil. Misalnya belajar "
                "selama 10 menit, membaca satu halaman, atau menyelesaikan "
                "satu bagian tugas.\n\n"

                "Tujuannya bukan langsung menjadi sangat produktif, "
                "tetapi membangun kembali rasa bahwa kamu masih mampu "
                "bergerak sedikit demi sedikit."
            )

        # ----------------------------------------------------
        # PERCAYA DIRI
        # ----------------------------------------------------

        if "percaya_diri" in contexts:

            return (
                "Kalau kamu sering merasa tidak cukup baik atau terus "
                "membandingkan diri dengan orang lain, coba ingat bahwa "
                "pencapaian orang lain tidak menunjukkan seluruh proses "
                "yang mereka jalani.\n\n"

                "Coba ubah fokus dari \"apakah aku lebih baik dari orang lain?\" "
                "menjadi \"apa satu hal yang bisa aku lakukan dengan lebih "
                "baik hari ini?\".\n\n"

                "Kesalahan juga tidak otomatis membuktikan bahwa kamu tidak "
                "mampu. Kesalahan bisa menjadi informasi tentang bagian "
                "mana yang masih perlu dipelajari atau dilatih."
            )

        # ----------------------------------------------------
        # DEFAULT
        # ----------------------------------------------------

        return (
            "Terima kasih sudah mau bercerita. Aku bisa memahami bahwa "
            "situasi yang sedang kamu hadapi mungkin tidak mudah, terutama "
            "kalau kamu sudah memikirkannya cukup lama.\n\n"

            "Kamu tidak harus langsung menemukan jawaban untuk semuanya. "
            "Coba mulai dengan mengidentifikasi satu hal yang paling "
            "mengganggu pikiranmu saat ini. Setelah itu kita bisa "
            "membahasnya secara perlahan.\n\n"

            "Kalau kamu nyaman, ceritakan sedikit lagi tentang apa yang "
            "paling membuatmu merasa berat sekarang."
        )


# ============================================================
# ACTION STRESS
# ============================================================

class ActionStressAdvice(Action):

    def name(self) -> Text:
        return "action_stress_advice"

    def run(
        self,
        dispatcher: CollectingDispatcher,
        tracker: Tracker,
        domain: Dict[Text, Any],
    ) -> List[Dict[Text, Any]]:

        message = tracker.latest_message.get("text", "")

        if detect_crisis(message):

            return send_crisis_response(dispatcher)

        contexts = detect_context(message)

        emotions = detect_emotional_state(message)

        action = ActionContextualSupport()

        response = action._single_context_response(
            contexts,
            emotions,
            message
        )

        dispatcher.utter_message(text=response)

        last_topic = contexts[0] if contexts else "stress"

        return [
            SlotSet("last_topic", last_topic)
        ]


# ============================================================
# ACTION ANXIETY
# ============================================================

class ActionAnxietyAdvice(Action):

    def name(self) -> Text:
        return "action_anxiety_advice"

    def run(
        self,
        dispatcher: CollectingDispatcher,
        tracker: Tracker,
        domain: Dict[Text, Any],
    ) -> List[Dict[Text, Any]]:

        message = tracker.latest_message.get("text", "")

        if detect_crisis(message):

            return send_crisis_response(dispatcher)

        contexts = detect_context(message)

        emotions = detect_emotional_state(message)

        action = ActionContextualSupport()

        response = action._single_context_response(
            contexts,
            emotions,
            message
        )

        dispatcher.utter_message(text=response)

        last_topic = contexts[0] if contexts else "cemas"

        return [
            SlotSet("last_topic", last_topic)
        ]


# ============================================================
# ACTION GEJALA EMOSIONAL (depression_symptom) - BARU
# Pengaman krisis dulu; selain itu respons templat berisi informasi
# umum + ajakan menghubungi konselor/psikolog, tanpa diagnosis.
# ============================================================

class ActionDepressionSupport(Action):

    def name(self) -> Text:
        return "action_depression_support"

    def run(
        self,
        dispatcher: CollectingDispatcher,
        tracker: Tracker,
        domain: Dict[Text, Any],
    ) -> List[Dict[Text, Any]]:

        message = tracker.latest_message.get("text", "")

        if detect_crisis(message):

            return send_crisis_response(dispatcher)

        dispatcher.utter_message(response="utter_depression_symptom")

        return [
            SlotSet("last_topic", "depresi")
        ]


# ============================================================
# ACTION FALLBACK AMAN (nlu_fallback) - BARU
# Pesan dengan confidence rendah tetap diperiksa kata kunci krisis
# sebelum dibalas permintaan klarifikasi.
# ============================================================

class ActionSafeFallback(Action):

    def name(self) -> Text:
        return "action_safe_fallback"

    def run(
        self,
        dispatcher: CollectingDispatcher,
        tracker: Tracker,
        domain: Dict[Text, Any],
    ) -> List[Dict[Text, Any]]:

        message = tracker.latest_message.get("text", "")

        if detect_crisis(message):

            return send_crisis_response(dispatcher)

        dispatcher.utter_message(response="utter_nlu_fallback")

        return []



# ============================================================
# ACTION OUT OF SCOPE
# Memeriksa kata kunci krisis lebih dahulu, lalu menjelaskan batas chatbot.
# ============================================================

class ActionOutOfScope(Action):
    def name(self) -> Text:
        return "action_out_of_scope"

    def run(
        self,
        dispatcher: CollectingDispatcher,
        tracker: Tracker,
        domain: Dict[Text, Any],
    ) -> List[Dict[Text, Any]]:
        message = tracker.latest_message.get("text", "")

        # Safety guard tetap didahulukan jika pesan mengandung indikasi krisis.
        if detect_crisis(message):
            return send_crisis_response(dispatcher)

        dispatcher.utter_message(response="utter_out_of_scope")
        return [SlotSet("last_topic", "out_of_scope")]


# ============================================================
# ACTION: LAYANAN INFORMASI KESEHATAN MENTAL (BARU)
# Intent: ask_definition, ask_symptoms, ask_causes, ask_coping,
#         ask_when_help, ask_campus_service, ask_info_menu
# ============================================================

def deliver_info(
    dispatcher: CollectingDispatcher,
    topic: str,
    intent: str,
) -> List[Dict[Text, Any]]:
    dispatcher.utter_message(text=build_info_message(topic, intent))
    return [SlotSet("last_topic_info", topic), SlotSet("last_topic", topic)]


class ActionProvideInformation(Action):

    def name(self) -> Text:
        return "action_provide_information"

    def run(
        self,
        dispatcher: CollectingDispatcher,
        tracker: Tracker,
        domain: Dict[Text, Any],
    ) -> List[Dict[Text, Any]]:

        message = (tracker.latest_message.get("text", "") or "").strip()
        intent = tracker.latest_message.get("intent", {}).get("name", "")

        # Pengaman krisis selalu didahulukan.
        if detect_crisis(message):
            return send_crisis_response(dispatcher)

        if intent == "ask_campus_service":
            dispatcher.utter_message(
                text=with_options(
                    CAMPUS_SERVICE_TEXT,
                    ["Kapan perlu bantuan profesional?", "Apa itu depresi?",
                     "Cara mengatasi kecemasan"],
                )
            )
            return []

        if intent == "ask_info_menu":
            nama = ", ".join(v["nama"] for v in KNOWLEDGE_BASE.values())
            dispatcher.utter_message(
                text=with_options(
                    "**Informasi yang bisa aku bantu jelaskan**\n\n"
                    f"Topik: {nama}.\n\n"
                    "Untuk setiap topik kamu bisa bertanya tentang pengertian, "
                    "ciri-ciri, penyebab, cara mengatasi, dan kapan perlu "
                    "bantuan profesional. Contoh: \"Apa itu burnout?\" atau "
                    "\"Cara mengatasi sulit tidur\". Kamu juga bisa langsung "
                    "bercerita kalau ada yang sedang membebani pikiranmu.",
                    default_menu_options(),
                )
            )
            return []

        topic = resolve_topic(tracker)

        if topic is None:
            dispatcher.utter_message(
                text=with_options(
                    "Aku bisa memberi informasi tentang stres akademik, "
                    "kecemasan, depresi, burnout, gangguan tidur, "
                    "overthinking, kesepian, percaya diri, dan motivasi "
                    "belajar. Topik mana yang ingin kamu ketahui?",
                    default_menu_options(),
                )
            )
            return []

        return deliver_info(dispatcher, topic, intent)


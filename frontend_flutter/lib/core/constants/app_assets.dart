/// Semua path gambar dikumpulkan di sini.
///
/// Untuk mengganti gambar, cukup timpa file di folder `assets/images/`
/// dengan NAMA YANG SAMA, atau ubah nama file di bawah ini.
class AppAssets {
  AppAssets._();

  /// Maskot robot MindCare (PNG transparan, tanpa latar putih).
  static const String robot = 'assets/images/robot.png';

  /// (Opsional) ilustrasi mahasiswa di bagian bawah menu Chat AI.
  /// Jika file belum ada, bagian ini otomatis tidak ditampilkan.
  static const String student = 'assets/images/student.png';

  /// (Opsional) gambar kartu layanan. Jika belum ada, dipakai ikon bawaan.
  static const String serviceInfo = 'assets/images/service_info.png';
  static const String serviceConsult = 'assets/images/service_consult.png';
}

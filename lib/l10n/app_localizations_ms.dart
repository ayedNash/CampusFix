// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appName => 'CampusFix';

  @override
  String get logoLabel => 'Logo CampusFix';

  @override
  String get initializing => 'Memulakan CampusFix...';

  @override
  String get tagline => 'Lapor. Semak. Salur.';

  @override
  String get welcome => 'Selamat datang ke CampusFix';

  @override
  String get home => 'Utama';

  @override
  String get report => 'Laporan';

  @override
  String get settings => 'Tetapan';

  @override
  String get campusMaintenance => 'PENYELENGGARAAN KAMPUS';

  @override
  String get homeHeading => 'Kampus yang lebih baik bermula dengan anda.';

  @override
  String get homeDescription =>
      'Laporkan masalah kemudahan dan kenal pasti unit penyelenggaraan yang sesuai.';

  @override
  String get reportActionHeading => 'Nampak sebarang kerosakan?';

  @override
  String get reportActionDescription =>
      'Hantar laporan kerosakan untuk penilaian berbantukan AI.';

  @override
  String get supportedFaultCategories => 'Kategori Kerosakan yang Disokong';

  @override
  String get electricalDescription =>
      'Lampu, suis, soket dan peralatan elektrik.';

  @override
  String get plumbingDescription =>
      'Paip bocor, pili, tandas dan masalah saliran.';

  @override
  String get facilitiesDescription =>
      'Pintu, perabot dan kelengkapan bangunan yang rosak.';

  @override
  String get howItWorks => 'Cara Ia Berfungsi';

  @override
  String get plannedWorkflow => 'Aliran kerja yang dirancang';

  @override
  String get workflowReport => 'Lapor';

  @override
  String get workflowReportDescription => 'Nyatakan lokasi dan kerosakan.';

  @override
  String get workflowReview => 'Semak';

  @override
  String get workflowReviewDescription => 'AI menilai kategori dan keutamaan.';

  @override
  String get workflowRoute => 'Salur';

  @override
  String get workflowRouteDescription => 'Kenal pasti unit penyelenggaraan.';

  @override
  String get importantInformation => 'Maklumat Penting';

  @override
  String get safetyNotice =>
      'CampusFix memberikan cadangan penyaluran. Jika terdapat bahaya segera, hubungi pihak keselamatan kampus atau perkhidmatan kecemasan secara langsung.';

  @override
  String get reportComingSoon => 'Borang laporan kerosakan belum tersedia.';

  @override
  String get interimSettings => 'Tetapan sementara untuk sesi ini.';

  @override
  String get reportFault => 'Lapor Kerosakan';

  @override
  String get campusLocation => 'Lokasi Kampus';

  @override
  String get faultDescription => 'Butiran Kerosakan';

  @override
  String get newFaultReport => 'LAPORAN KEROSAKAN BAHARU';

  @override
  String get reportHeading => 'Beritahu kami apa yang berlaku.';

  @override
  String get reportInstructions =>
      'Berikan maklumat yang jelas untuk membantu mengenal pasti masalah penyelenggaraan.';

  @override
  String get reportLocationHint => 'cth. Blok A, Bilik 204';

  @override
  String get reportLocationHelper => 'Nyatakan bangunan, tingkat atau bilik.';

  @override
  String get reportLocationRequired => 'Sila masukkan lokasi kampus.';

  @override
  String get reportDescriptionHint => 'Terangkan masalah kerosakan...';

  @override
  String get reportDescriptionHelper => 'Berikan maklumat khusus.';

  @override
  String get reportDescriptionRequired => 'Sila terangkan kerosakan.';

  @override
  String reportCharacterCount(int count) {
    return '$count aksara';
  }

  @override
  String get reportingTips => 'Panduan Laporan';

  @override
  String get reportingTipEquipment => 'Kenal pasti peralatan yang terjejas.';

  @override
  String get reportingTipDamage =>
      'Terangkan kerosakan atau tanda yang kelihatan.';

  @override
  String get reportingTipSafety =>
      'Nyatakan sebarang risiko keselamatan segera.';

  @override
  String get reportValidated => 'Laporan Disahkan';

  @override
  String get reportValidatedMessage =>
      'Laporan anda sedia untuk dianalisis. Tiada permintaan AI dihantar.';

  @override
  String get clearReport => 'Kosongkan Laporan';

  @override
  String get clearReportTitle => 'Kosongkan laporan ini?';

  @override
  String get clearReportMessage =>
      'Lokasi dan butiran yang dimasukkan akan dipadamkan.';

  @override
  String get cancel => 'Batal';

  @override
  String get clear => 'Kosongkan';

  @override
  String get analyzeReport => 'Analisis Laporan';

  @override
  String get analyzingReport => 'Sedang menganalisis laporan anda';

  @override
  String get analysisComplete => 'Analisis Selesai';

  @override
  String get triageResult => 'Hasil Penilaian';

  @override
  String get category => 'Kategori';

  @override
  String get priority => 'Keutamaan';

  @override
  String get assignedUnit => 'Unit Penyelenggaraan';

  @override
  String get reportSummary => 'Ringkasan Laporan';

  @override
  String get manualReviewRequired => 'Semakan Manual Diperlukan';

  @override
  String get reportAnotherFault => 'Lapor Kerosakan Lain';

  @override
  String get backToHome => 'Kembali ke Laman Utama';

  @override
  String get tryAgain => 'Cuba Lagi';

  @override
  String get connectionFailed => 'Sambungan Gagal';

  @override
  String get requestTimeout => 'Permintaan Melebihi Had Masa';

  @override
  String get authenticationFailed => 'Pengesahan Gagal';

  @override
  String get invalidResponse => 'Respons Tidak Sah';

  @override
  String get language => 'Bahasa';

  @override
  String get appearance => 'Paparan';

  @override
  String get system => 'Sistem';

  @override
  String get light => 'Cerah';

  @override
  String get dark => 'Gelap';

  @override
  String get saveSettings => 'Simpan Tetapan';

  @override
  String get electrical => 'Elektrik';

  @override
  String get plumbing => 'Sistem Paip';

  @override
  String get facilities => 'Kemudahan';

  @override
  String get unknown => 'Tidak Diketahui';

  @override
  String get low => 'Rendah';

  @override
  String get medium => 'Sederhana';

  @override
  String get high => 'Tinggi';

  @override
  String get success => 'Berjaya';

  @override
  String get warning => 'Amaran';

  @override
  String get error => 'Ralat';

  @override
  String get information => 'Maklumat';

  @override
  String get previewTitle => 'Pratonton sementara asas antara muka';

  @override
  String get english => 'English';

  @override
  String get malay => 'Bahasa Melayu';

  @override
  String get sampleInputs => 'Input contoh';

  @override
  String get locationHint => 'Contoh: Blok A, Tingkat 2';

  @override
  String get faultHint => 'Contoh: Lampu di koridor berkelip.';

  @override
  String get locationRequired => 'Masukkan lokasi kampus.';

  @override
  String get faultRequired => 'Masukkan butiran kerosakan.';

  @override
  String get validateSample => 'Semak Contoh';

  @override
  String get previewSuccess =>
      'Ujian komponen berjaya. Tiada permintaan AI dihantar.';

  @override
  String get statusIndicators => 'Penunjuk status';
}

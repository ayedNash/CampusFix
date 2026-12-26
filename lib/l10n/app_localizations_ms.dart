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
      'Terangkan kerosakan di kampus untuk mendapatkan cadangan unit penyelenggaraan.';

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
  String get liveAnalysisDescription =>
      'Analisis Laporan menghantar draf ini kepada perkhidmatan AI yang dikonfigurasi untuk pengelasan dan cadangan penyaluran.';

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
  String get mockAnalysisMode => 'Mod Analisis Simulasi';

  @override
  String get mockAnalysisDescription =>
      'Laporan dianalisis menggunakan peraturan pengelasan luar talian. Perkhidmatan AI sebenar belum disambungkan.';

  @override
  String get mockAnalysisCompleted => 'Analisis simulasi selesai';

  @override
  String get mockAnalysisFailed => 'Analisis simulasi gagal';

  @override
  String get mockConnectionTitle => 'Kegagalan sambungan simulasi';

  @override
  String get mockAuthenticationTitle => 'Kegagalan pengesahan simulasi';

  @override
  String get mockConfigTitle => 'Kegagalan konfigurasi simulasi';

  @override
  String get mockInvalidResponseTitle => 'Respons simulasi tidak sah';

  @override
  String get triageUnavailableTitle => 'Analisis tidak tersedia';

  @override
  String get triageUnexpectedTitle => 'Kegagalan analisis tidak dijangka';

  @override
  String get mockConfigFailure =>
      'Simulasi menghasilkan kegagalan konfigurasi.';

  @override
  String get mockConnectionFailure =>
      'Simulasi menghasilkan kegagalan sambungan.';

  @override
  String get mockAuthenticationFailure =>
      'Simulasi menghasilkan kegagalan pengesahan.';

  @override
  String get reportServiceUnavailable =>
      'Analisis tidak tersedia buat sementara waktu.';

  @override
  String get reportUnexpectedFailure =>
      'Masalah perkhidmatan yang tidak dijangka menghalang analisis.';

  @override
  String get reportAnalysisCancelled =>
      'Analisis dibatalkan. Draf anda masih tersedia.';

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
  String get analyzingReportTitle => 'Analisis Laporan';

  @override
  String get processingDescription =>
      'Perkhidmatan AI sedang menilai kerosakan, keutamaan dan unit penyelenggaraan yang dicadangkan. Pemuatan model mungkin mengambil masa tambahan.';

  @override
  String get processingReport => 'Sedang memproses laporan...';

  @override
  String get cancelAnalysis => 'Batalkan Analisis';

  @override
  String get triagePreview => 'Pratonton Antara Muka';

  @override
  String get triagePreviewNotice =>
      'Pratonton ini menggunakan contoh yang ditetapkan secara berasingan daripada laporan anda.';

  @override
  String get previewWaiting => 'Menunggu hasil contoh';

  @override
  String get previewProcessingDescription =>
      'Skrin ini menunjukkan cara analisis akan mengenal pasti kategori kerosakan, keutamaan dan unit penyelenggaraan.';

  @override
  String get openTriagePreview => 'Buka Pratonton Antara Muka';

  @override
  String get previewOutcome => 'Hasil contoh';

  @override
  String get showPreviewOutcome => 'Papar Hasil Contoh';

  @override
  String get suggestedMaintenanceUnit => 'Cadangan Unit Penyelenggaraan';

  @override
  String get electricalMaintenance => 'Penyelenggaraan Elektrik';

  @override
  String get plumbingMaintenance => 'Penyelenggaraan Sistem Paip';

  @override
  String get facilitiesMaintenance => 'Penyelenggaraan Kemudahan';

  @override
  String get notAssigned => 'Belum Ditugaskan';

  @override
  String get manualReviewNotRequired => 'Semakan Manual Tidak Diperlukan';

  @override
  String get manualReviewExplanation =>
      'Maklumat tambahan mungkin diperlukan sebelum laporan ini disalurkan.';

  @override
  String get editReport => 'Edit Laporan';

  @override
  String get routingDisclaimer =>
      'Cadangan penyaluran sahaja. Tiada tiket penyelenggaraan dihantar.';

  @override
  String get aiRoutingRecommendation =>
      'Cadangan penyaluran yang dijana oleh AI';

  @override
  String analysisElapsed(String seconds) {
    return 'Masa analisis: $seconds s';
  }

  @override
  String get analysisError => 'Ralat Analisis';

  @override
  String get unableToConnect => 'Tidak Dapat Menyambung';

  @override
  String get connectionErrorDescription =>
      'Perkhidmatan AI CampusFix tidak dapat dihubungi. Semak sambungan rangkaian dan tetapan perkhidmatan.';

  @override
  String get requestTimedOut => 'Permintaan Melebihi Had Masa';

  @override
  String get timeoutErrorDescription =>
      'Perkhidmatan mengambil masa terlalu lama untuk memberikan respons. Sila cuba lagi.';

  @override
  String get authenticationErrorDescription =>
      'Perkhidmatan tidak dapat mengesahkan permintaan anda. Semak token API dalam Tetapan.';

  @override
  String get invalidAiResponse => 'Respons AI Tidak Sah';

  @override
  String get invalidAiResponseDescription =>
      'Hasil yang diterima tidak dapat disahkan. Tiada pengelasan dipaparkan.';

  @override
  String get serviceNotConfigured => 'Perkhidmatan Belum Dikonfigurasi';

  @override
  String get notConfiguredDescription =>
      'Simpan URL perkhidmatan, token API dan model yang sah dalam Tetapan. Binaan nyahpepijat menerima HTTP atau HTTPS. Binaan profil dan keluaran memerlukan HTTPS.';

  @override
  String get originalReportAvailable => 'Laporan asal anda masih boleh diedit.';

  @override
  String get openSettings => 'Buka Tetapan';

  @override
  String get previewElectricalHigh => 'Elektrik · Tinggi';

  @override
  String get previewElectricalLocation => 'Blok A, koridor tingkat bawah';

  @override
  String get previewElectricalDescription =>
      'Asap keluar dari panel elektrik di sebelah tangga.';

  @override
  String get previewElectricalSummary =>
      'Asap dilaporkan pada panel elektrik di sebelah tangga.';

  @override
  String get previewPlumbingMedium => 'Sistem Paip · Sederhana';

  @override
  String get previewPlumbingLocation => 'Blok B, tandas tingkat dua';

  @override
  String get previewPlumbingDescription =>
      'Air bertakung di bawah singki. Paip di bawahnya menitis.';

  @override
  String get previewPlumbingSummary =>
      'Paip di bawah singki tandas menitis dan air bertakung di bawahnya.';

  @override
  String get previewFacilitiesLow => 'Kemudahan · Rendah';

  @override
  String get previewFacilitiesLocation => 'Perpustakaan, bilik belajar 3';

  @override
  String get previewFacilitiesDescription =>
      'Satu pintu almari di bilik belajar mempunyai engsel longgar.';

  @override
  String get previewFacilitiesSummary =>
      'Engsel pintu almari di bilik belajar longgar.';

  @override
  String get previewUnknown => 'Kategori dan keutamaan tidak diketahui';

  @override
  String get previewUnknownLocation => 'Blok C, pintu masuk timur';

  @override
  String get previewUnknownDescription =>
      'Ada masalah berhampiran pintu masuk timur. Saya tidak nampak apa yang rosak.';

  @override
  String get previewUnknownSummary =>
      'Masalah dilaporkan berhampiran pintu masuk timur. Peralatan yang terjejas dan tanda kerosakan tidak dinyatakan.';

  @override
  String get previewUnknownPriority => 'Elektrik · Keutamaan tidak diketahui';

  @override
  String get previewUnknownPriorityLocation => 'Blok sains, pelantar tangga';

  @override
  String get previewUnknownPriorityDescription =>
      'Satu lampu di pelantar tangga berkelip. Saya tidak dapat memeriksa lampu lain.';

  @override
  String get previewUnknownPrioritySummary =>
      'Satu lampu di pelantar tangga berkelip. Keadaan lampu lain tidak diketahui.';

  @override
  String get previewKnownReview => 'Kemudahan · Rendah · Semakan manual';

  @override
  String get previewKnownReviewLocation =>
      'Kafeteria, ruang tempat duduk utara';

  @override
  String get previewKnownReviewDescription =>
      'Penyandar sebuah kerusi yang tidak digunakan longgar. Saya tidak mencatat nombor mejanya.';

  @override
  String get previewKnownReviewSummary =>
      'Penyandar sebuah kerusi yang tidak digunakan longgar. Nombor mejanya tidak dilaporkan.';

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
  String get preferencesAutoSave =>
      'Bahasa dan paparan disimpan secara automatik.';

  @override
  String get preferencesSaved => 'Keutamaan disimpan.';

  @override
  String get preferencesSaveFailed =>
      'Keutamaan tidak dapat disimpan. Perubahan anda hanya digunakan untuk sesi ini.';

  @override
  String get preferencesLoadFailed =>
      'Keutamaan yang disimpan tidak dapat dimuatkan. Tetapan lalai akan digunakan.';

  @override
  String get preferencesReset => 'Keutamaan lalai dipulihkan.';

  @override
  String get preferencesResetFailed =>
      'Tetapan lalai digunakan untuk sesi ini. Keutamaan yang disimpan tidak dapat ditetapkan semula.';

  @override
  String get settingsIntroduction =>
      'Urus sambungan perkhidmatan dan keutamaan aplikasi anda.';

  @override
  String get serviceConfiguration => 'Konfigurasi Perkhidmatan';

  @override
  String get serviceBaseUrl => 'URL Asas Perkhidmatan';

  @override
  String get serviceBaseUrlExample => 'https://campusfix.example';

  @override
  String get serviceBaseUrlHelper =>
      'Masukkan URL asas yang diberikan oleh hos perkhidmatan anda.';

  @override
  String get serviceBaseUrlRequired => 'Masukkan URL asas perkhidmatan.';

  @override
  String get serviceBaseUrlInvalid =>
      'Masukkan URL asas HTTP atau HTTPS yang sah.';

  @override
  String get serviceBaseUrlEndpoint =>
      'Masukkan URL asas tanpa /api/chat/completions.';

  @override
  String get httpServiceWarning =>
      'HTTP tidak menyulitkan bukti kelayakan atau data laporan.';

  @override
  String get apiToken => 'Token API';

  @override
  String get apiTokenHelper =>
      'Masukkan token API yang dikeluarkan untuk perkhidmatan ini.';

  @override
  String get apiTokenRequired => 'Masukkan token API.';

  @override
  String get apiTokenInvalid =>
      'Gunakan token tanpa ruang di tengah atau aksara kawalan.';

  @override
  String get showApiToken => 'Tunjukkan token API';

  @override
  String get hideApiToken => 'Sembunyikan token API';

  @override
  String get modelIdentifier => 'Pengecam Model';

  @override
  String get modelIdentifierExample => 'campusfix-triage';

  @override
  String get modelIdentifierHelper =>
      'Gunakan ID model yang tepat daripada hos perkhidmatan.';

  @override
  String get modelIdentifierRequired => 'Masukkan pengecam model.';

  @override
  String get serviceConfigurationSaved =>
      'Konfigurasi disimpan. Token API disimpan dengan selamat. Sambungan belum diuji.';

  @override
  String get serviceConfigurationSaving => 'Menyimpan konfigurasi…';

  @override
  String get serviceConfigurationRestoreFailed =>
      'Konfigurasi perkhidmatan yang disimpan tidak dapat dipulihkan. Semak tetapan dan simpan sekali lagi, atau tetapkan semula Tetapan.';

  @override
  String get serviceConfigurationSaveFailed =>
      'Konfigurasi tidak dapat disimpan. Semak tetapan dan cuba lagi.';

  @override
  String get serviceConfigurationRecoveryRequired =>
      'Konfigurasi perkhidmatan yang disimpan tidak dapat dipulihkan. Tetapkan semula Tetapan atau masukkan konfigurasi sekali lagi.';

  @override
  String get serviceConfigurationResetFailed =>
      'Konfigurasi perkhidmatan tidak dapat dipadam sepenuhnya. Cuba tetapkan semula Tetapan sekali lagi.';

  @override
  String get serviceResetting => 'Menetapkan semula Tetapan…';

  @override
  String get confirmServiceDestinationTitle => 'Guna semula token API?';

  @override
  String confirmServiceDestinationMessage(String destination) {
    return 'Alamat perkhidmatan berubah kepada $destination. Guna semula token API yang disimpan untuk alamat ini, atau batalkan dan masukkan token lain.';
  }

  @override
  String get confirmServiceDestination => 'Guna Semula Token';

  @override
  String get serviceDestinationConfirmationRequired =>
      'Sahkan penggunaan semula token untuk alamat perkhidmatan baharu atau masukkan token lain.';

  @override
  String get connectionStatus => 'Status Sambungan';

  @override
  String get notConfigured => 'Belum Dikonfigurasi';

  @override
  String get configuredNotTested => 'Dikonfigurasi — Belum Diuji';

  @override
  String get unsavedServiceChanges =>
      'Perubahan konfigurasi anda belum disimpan.';

  @override
  String get testConnection => 'Uji Sambungan';

  @override
  String get testConnectionUnavailable =>
      'Uji Sambungan belum tersedia. Anda boleh menganalisis laporan dengan konfigurasi sah yang disimpan.';

  @override
  String get languagePreferenceHelper =>
      'Pilih bahasa yang digunakan dalam CampusFix.';

  @override
  String get appearancePreferenceHelper =>
      'Pilih tema atau ikut tetapan peranti anda.';

  @override
  String get systemAppearance => 'Ikut Sistem';

  @override
  String get lightAppearance => 'Mod Cerah';

  @override
  String get darkAppearance => 'Mod Gelap';

  @override
  String get aboutCampusFix => 'Tentang CampusFix';

  @override
  String applicationVersion(String version, String buildNumber) {
    return 'Versi $version ($buildNumber)';
  }

  @override
  String get campusFixCourse => 'ITT632 Mobile Computing';

  @override
  String get campusFixProject => 'Penilaian Laporan Kerosakan Kampus';

  @override
  String get aboutCampusFixDescription =>
      'CampusFix mengelaskan kerosakan di kampus dan mencadangkan unit penyelenggaraan.';

  @override
  String get campusFixDevelopmentPreview => 'Pratonton pembangunan';

  @override
  String get resetSettings => 'Tetapkan Semula Tetapan';

  @override
  String get resetSettingsTitle => 'Tetapkan semula tetapan?';

  @override
  String get resetSettingsMessage =>
      'Tindakan ini akan memadam alamat perkhidmatan, model dan token API yang disimpan serta memulihkan bahasa dan paparan lalai.';

  @override
  String get reset => 'Tetapkan Semula';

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

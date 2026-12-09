// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Personal Expense Tracker';

  @override
  String get addExpense => 'Tambah Pengeluaran';

  @override
  String get delete => 'Hapus';

  @override
  String get totalExpense => 'Total Pengeluaran';

  @override
  String get expenseName => 'Nama Pengeluaran';

  @override
  String get amount => 'Nominal';

  @override
  String get location => 'Lokasi';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get enterExpenseName => 'Masukkan nama pengeluaran';

  @override
  String get enterAmount => 'Masukkan nominal (Rp)';

  @override
  String get getLocation => 'Ambil Titik Lokasi (LBS)';

  @override
  String get save => 'Simpan Pengeluaran';

  @override
  String get startApp => 'Mulai Pencatatan';

  @override
  String get homeTab => 'Beranda';

  @override
  String get reportTab => 'Laporan & Profil';

  @override
  String get simulatedData => 'Data Simulasi API';

  @override
  String get detailExpense => 'Detail Pengeluaran';

  @override
  String get languageSetting => 'Pengaturan Bahasa';
}

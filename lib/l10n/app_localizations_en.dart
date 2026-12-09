// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Personal Expense Tracker';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get delete => 'Delete';

  @override
  String get totalExpense => 'Total Expense';

  @override
  String get expenseName => 'Expense Name';

  @override
  String get amount => 'Amount';

  @override
  String get location => 'Location';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get enterExpenseName => 'Enter expense name';

  @override
  String get enterAmount => 'Enter amount (Rp)';

  @override
  String get getLocation => 'Get Location Coordinates (LBS)';

  @override
  String get save => 'Save Expense';

  @override
  String get startApp => 'Start Recording';

  @override
  String get homeTab => 'Home';

  @override
  String get reportTab => 'Report & Profile';

  @override
  String get simulatedData => 'Simulated API Data';

  @override
  String get detailExpense => 'Expense Detail';

  @override
  String get languageSetting => 'Language Settings';
}

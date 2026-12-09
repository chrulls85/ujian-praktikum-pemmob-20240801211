import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../lib/l10n/app_localizations.dart';
import '../lib/models/expense.dart';
import '../lib/main.dart';

void main() {
  // 1. Unit Test Model (Expense.fromJson + nilai simulasi amount)
  test('Unit Test 1: Expense.fromJson menerapkan nilai simulasi id * 10000', () {
    final jsonFromApi = {'id': 3, 'title': 'Contoh Pengeluaran API'};
    final expense = Expense.fromJson(jsonFromApi);

    expect(expense.id, 3);
    expect(expense.title, 'Contoh Pengeluaran API');
    expect(expense.amount, 30000); // 3 * 10000
    expect(expense.isSimulated, true);
  });

  // 2. Unit Test Perhitungan Total (saat item ditambah dan dihapus)
  test('Unit Test 2: Perhitungan total nominal saat item ditambah & dihapus', () {
    final list = <Expense>[
      Expense(id: 1, title: 'Kopi', amount: 15000, latitude: 0, longitude: 0),
      Expense(id: 2, title: 'Makan Siang', amount: 25000, latitude: 0, longitude: 0),
    ];

    expect(calculateTotalExpense(list), 40000);

    // Tambah item
    list.add(Expense(id: 3, title: 'Print Tugas', amount: 10000, latitude: 0, longitude: 0));
    expect(calculateTotalExpense(list), 50000);

    // Hapus item
    list.removeWhere((e) => e.id == 1);
    expect(calculateTotalExpense(list), 35000);
  });

  // 3. Widget Test Antarmuka (Label Total Pengeluaran & AppBar memuat NIM)
  testWidgets('Widget Test 3: Menampilkan AppBar dengan NIM dan Total Pengeluaran', (tester) async {
    final sampleExpenses = [
      Expense(id: 1, title: 'Beli Buku', amount: 50000, latitude: 0, longitude: 0),
    ];

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('id'), Locale('en')],
        home: Scaffold(
          appBar: AppBar(title: const Text('Personal Expense Tracker - $studentNim')),
          body: HomeScreen(
            expenses: sampleExpenses,
            isLoading: false,
            onDelete: (_) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining(studentNim), findsOneWidget);
    expect(find.text('Total Pengeluaran'), findsOneWidget);
    expect(find.text('Rp 50000'), findsOneWidget);
  });
}
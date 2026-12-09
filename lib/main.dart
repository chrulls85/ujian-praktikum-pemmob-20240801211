import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'models/expense.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'services/location_service.dart';

// Identitas Mahasiswa
const String studentNim = '20240801211';
const String studentName = 'Muhammad Chairul Sholeh';
const String studentClass = 'KH001';

void main() {
  runApp(const ExpenseTrackerApp());
}

int calculateTotalExpense(List<Expense> expenses) {
  return expenses.fold(0, (sum, item) => sum + item.amount);
}

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('en');

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _changeLanguage(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Personal Expense Tracker - $studentNim',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: _themeMode,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('id'),
        Locale('en'),
      ],
      home: SplashScreen(
        onToggleTheme: _toggleTheme,
        onChangeLanguage: _changeLanguage,
        currentLocale: _locale,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

// HALAMAN 1: SPLASH / ONBOARDING
class SplashScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final ValueChanged<Locale> onChangeLanguage;
  final Locale currentLocale;
  final bool isDarkMode;

  const SplashScreen({
    super.key,
    required this.onToggleTheme,
    required this.onChangeLanguage,
    required this.currentLocale,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_balance_wallet, size: 88, color: Colors.indigo),
              const SizedBox(height: 20),
              Text(
                l10n.appTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '$studentName\nNIM: $studentNim (Ganjil)',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MainNavigationScreen(
                        onToggleTheme: onToggleTheme,
                        onChangeLanguage: onChangeLanguage,
                        currentLocale: currentLocale,
                        isDarkMode: isDarkMode,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward),
                label: Text(l10n.startApp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// WRAPPER NAVIGASI UTAMA (BottomNavigationBar)
class MainNavigationScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ValueChanged<Locale> onChangeLanguage;
  final Locale currentLocale;
  final bool isDarkMode;

  const MainNavigationScreen({
    super.key,
    required this.onToggleTheme,
    required this.onChangeLanguage,
    required this.currentLocale,
    required this.isDarkMode,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  List<Expense> _expenses = [];
  bool _isLoading = true;

  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    try {
      // 1. Muat dari Local JSON terlebih dahulu
      List<Expense> localData = await _storageService.loadExpenses();
      if (localData.isEmpty) {
        // 2. Jika kosong, ambil 5 data awal dari REST API lalu simpan
        localData = await _apiService.fetchInitialExpenses();
        await _storageService.saveExpenses(localData);
      }
      setState(() => _expenses = localData);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _addExpense(Expense newExpense) async {
    setState(() => _isLoading = true);
    try {
      final created = await _apiService.createExpense(newExpense, studentNim);
      setState(() {
        _expenses.insert(0, created);
      });
      await _storageService.saveExpenses(_expenses);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengeluaran berhasil disimpan!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteExpense(int id) async {
    setState(() => _isLoading = true);
    try {
      await _apiService.deleteExpense(id);
      setState(() {
        _expenses.removeWhere((item) => item.id == id);
      });
      await _storageService.saveExpenses(_expenses);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pengeluaran dihapus')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final String appBarTitle = '$studentNim - ${l10n.appTitle}';

    final pages = [
      HomeScreen(
        expenses: _expenses,
        isLoading: _isLoading,
        onDelete: _deleteExpense,
      ),
      ReportSettingsScreen(
        expenses: _expenses,
        currentLocale: widget.currentLocale,
        onChangeLanguage: widget.onChangeLanguage,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle, style: const TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            tooltip: l10n.darkMode,
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: pages[_selectedIndex],
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<Expense>(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
          if (result != null) {
            await _addExpense(result);
          }
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.addExpense),
      )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.grid_view), label: l10n.homeTab),
          BottomNavigationBarItem(icon: const Icon(Icons.pie_chart), label: l10n.reportTab),
        ],
      ),
    );
  }
}

// HALAMAN 2: HALAMAN UTAMA DAFTAR PENGELUARAN
class HomeScreen extends StatelessWidget {
  final List<Expense> expenses;
  final bool isLoading;
  final Function(int) onDelete;

  const HomeScreen({
    super.key,
    required this.expenses,
    required this.isLoading,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final int total = calculateTotalExpense(expenses);

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.totalExpense,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Rp $total',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
            itemCount: expenses.length,
            itemBuilder: (context, index) {
              final item = expenses[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailExpenseScreen(expense: item),
                      ),
                    );
                  },
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (item.isSimulated)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade200,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            l10n.simulatedData,
                            style: const TextStyle(fontSize: 10, color: Colors.black87),
                          ),
                        ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.note.isNotEmpty) Text(item.note),
                      Text(
                        'Rp ${item.amount}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: l10n.delete,
                    onPressed: () => onDelete(item.id),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// HALAMAN 3: TAMBAH PENGELUARAN BARU (Form + Validasi + LBS)
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final LocationService _locationService = LocationService();

  double _lat = LocationService.fallbackLat;
  double _lng = LocationService.fallbackLng;
  bool _isGettingLocation = false;

  Future<void> _fetchLocation() async {
    setState(() => _isGettingLocation = true);
    final coords = await _locationService.getCurrentCoordinates();
    setState(() {
      _lat = coords[0];
      _lng = coords[1];
      _isGettingLocation = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lokasi didapat: $_lat, $_lng')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.addExpense)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: l10n.expenseName,
                  hintText: l10n.enterExpenseName,
                  border: const OutlineInputBorder(),
                ),
                validator: (val) =>
                (val == null || val.trim().isEmpty) ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.amount,
                  hintText: l10n.enterAmount,
                  border: const OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Nominal tidak boleh kosong';
                  if (int.tryParse(val) == null) return 'Masukkan angka yang valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _isGettingLocation ? null : _fetchLocation,
                icon: _isGettingLocation
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.my_location),
                label: Text(l10n.getLocation),
              ),
              const SizedBox(height: 8),
              Text('${l10n.location}: $_lat, $_lng', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final newExpense = Expense(
                      id: DateTime.now().millisecondsSinceEpoch,
                      title: _titleController.text.trim(),
                      amount: int.parse(_amountController.text.trim()),
                      latitude: _lat,
                      longitude: _lng,
                      isSimulated: false,
                    );
                    Navigator.pop(context, newExpense);
                  }
                },
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HALAMAN 4: DETAIL PENGELUARAN
class DetailExpenseScreen extends StatelessWidget {
  final Expense expense;
  const DetailExpenseScreen({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.detailExpense)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.expenseName, style: const TextStyle(color: Colors.grey)),
                Text(expense.title, style: Theme.of(context).textTheme.titleLarge),
                const Divider(height: 24),
                Text(l10n.amount, style: const TextStyle(color: Colors.grey)),
                Text(
                  'Rp ${expense.amount}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const Divider(height: 24),
                Text(l10n.location, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red),
                    const SizedBox(width: 8),
                    Text('Lat: ${expense.latitude}, Lng: ${expense.longitude}'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// HALAMAN 5: LAPORAN & PENGATURAN (i18n ID/EN & Profil Mahasiswa)
class ReportSettingsScreen extends StatelessWidget {
  final List<Expense> expenses;
  final Locale currentLocale;
  final ValueChanged<Locale> onChangeLanguage;

  const ReportSettingsScreen({
    super.key,
    required this.expenses,
    required this.currentLocale,
    required this.onChangeLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final int total = calculateTotalExpense(expenses);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: const Text(studentName, style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('NIM: $studentNim (Ganjil) | Kelas: $studentClass\nPaket 2: Personal Expense Tracker'),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.totalExpense, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Jumlah Transaksi: ${expenses.length} item'),
                Text('Total Nominal: Rp $total', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.languageSetting, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'id', label: Text('Indonesia (ID)')),
                    ButtonSegment(value: 'en', label: Text('English (EN)')),
                  ],
                  selected: {currentLocale.languageCode},
                  onSelectionChanged: (Set<String> newSelection) {
                    onChangeLanguage(Locale(newSelection.first));
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
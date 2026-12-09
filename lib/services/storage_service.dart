import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import '../models/expense.dart';

class StorageService {
  static String _webMemoryCache = '';

  Future<File> get _localFile async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/expenses.json');
  }

  Future<List<Expense>> loadExpenses() async {
    try {
      String contents = '';
      if (kIsWeb) {
        contents = _webMemoryCache;
      } else {
        final file = await _localFile;
        if (!await file.exists()) return [];
        contents = await file.readAsString();
      }
      if (contents.isEmpty) return [];
      final List<dynamic> jsonList = jsonDecode(contents);
      return jsonList.map((e) => Expense.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    final jsonString = jsonEncode(expenses.map((e) => e.toJson()).toList());
    if (kIsWeb) {
      _webMemoryCache = jsonString;
      return;
    }
    final file = await _localFile;
    await file.writeAsString(jsonString);
  }
}
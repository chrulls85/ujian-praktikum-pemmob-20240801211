import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/expense.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/posts';

  Future<List<Expense>> fetchInitialExpenses() async {
    final response = await http.get(Uri.parse('$baseUrl?_limit=5'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Expense.fromJson(json)).toList();
    } else {
      throw Exception('Gagal memuat data awal dari API');
    }
  }

  Future<Expense> createExpense(Expense expense, String nim) async {
    // Aturan NIM Ganjil: Cantumkan NIM pada deskripsi/catatan data POST
    final String noteWithNim = expense.note.isEmpty
        ? 'Catatan NIM: $nim'
        : '${expense.note} (NIM: $nim)';

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'title': expense.title,
        'body': noteWithNim,
        'note': noteWithNim,
        'amount': expense.amount,
        'latitude': expense.latitude,
        'longitude': expense.longitude,
        'userId': 1,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Expense(
        id: DateTime.now().millisecondsSinceEpoch % 100000,
        title: expense.title,
        note: noteWithNim,
        amount: expense.amount,
        latitude: expense.latitude,
        longitude: expense.longitude,
        isSimulated: false,
      );
    } else {
      throw Exception('Gagal mengirim data POST');
    }
  }

  Future<bool> deleteExpense(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    return response.statusCode == 200 || response.statusCode == 204;
  }
}
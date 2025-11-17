
// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // GANTI INI jika backend di mesin lain atau di HP: contoh "http://192.168.1.10:8000"
  static const String BASE_URL = "http://127.0.0.1:8000";

  static Future<Map<String, dynamic>> submitSurvey(Map<String, dynamic> payload) async {
    final url = Uri.parse("$BASE_URL/submit");
    final res = await http.post(url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload));
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } else {
      throw Exception("Failed to submit: ${res.statusCode} ${res.body}");
    }
  }

  static Future<List<dynamic>> fetchResults() async {
    final url = Uri.parse("$BASE_URL/results");
    final res = await http.get(url);
    if (res.statusCode == 200) {
      return jsonDecode(res.body) as List<dynamic>;
    } else {
      throw Exception("Failed to fetch results");
    }
  }
}

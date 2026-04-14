import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/storage.dart';

class ApiService {
  static const String baseUrl = "http://127.0.0.1:8000";

  // ---------------- HEADERS ----------------
  static Future<Map<String, String>> _headers() async {
    final token = await Storage.getToken();

    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  // ---------------- LOGIN ----------------
  static Future<String?> login(String email, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": email,
        "password": password,
      }),
    );

    print("LOGIN RESPONSE: ${res.body}");

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final token = data["token"];

      await Storage.saveToken(token);
      return token;
    }

    return null;
  }

  // ---------------- REGISTER ----------------
  static Future<bool> register(
      String name, String email, String password) async {
    final res = await http.post(
      Uri.parse("$baseUrl/auth/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password
      }),
    );

    print("REGISTER RESPONSE: ${res.body}");

    return res.statusCode == 200;
  }

  // ---------------- CREATE EXAM ----------------
  static Future<bool> createExam(
      String title, int duration, List questions) async {
    final res = await http.post(
      Uri.parse("$baseUrl/exam/create-exam"),
      headers: await _headers(),
      body: jsonEncode({
        "title": title,
        "duration": duration,
        "questions": questions,
      }),
    );

    print("CREATE EXAM: ${res.body}");

    return res.statusCode == 200;
  }

  // ---------------- GET SINGLE EXAM ----------------
  static Future<Map<String, dynamic>?> getExam(String examId) async {
    final res = await http.get(
      Uri.parse("$baseUrl/exam/get-exam/$examId"),
      headers: await _headers(),
    );

    print("GET EXAM RESPONSE: ${res.body}");

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }

    return null;
  }

  // ---------------- LIST EXAMS ----------------
  static Future<List> getExams() async {
    final res = await http.get(
      Uri.parse("$baseUrl/exam/list"),
      headers: await _headers(),
    );

    print("EXAMS LIST: ${res.body}");

    return jsonDecode(res.body);
  }

  // ---------------- SUBMIT EXAM ----------------
  static Future<bool> submitExam(String examId, List answers) async {
    final res = await http.post(
      Uri.parse("$baseUrl/exam/submit"),
      headers: await _headers(),
      body: jsonEncode({
        "exam_id": examId,
        "answers": answers,
      }),
    );

    print("SUBMIT RESPONSE: ${res.body}");

    return res.statusCode == 200;
  }

  // ---------------- USERS (ADMIN) ----------------
  static Future<List> getUsers() async {
    final res = await http.get(
      Uri.parse("$baseUrl/admin/users"),
      headers: await _headers(),
    );

    return jsonDecode(res.body);
  }

  static Future<bool> changeRole(String userId, String role) async {
    final res = await http.patch(
      Uri.parse("$baseUrl/admin/change-role/$userId?new_role=$role"),
      headers: await _headers(),
    );

    print("ROLE CHANGE: ${res.body}");

    return res.statusCode == 200;
  }

  // ---------------- LOGOUT ----------------
  static Future<void> logout() async {
    await Storage.clear();
  }
}
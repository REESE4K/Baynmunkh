  import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';



class ApiService {
  // 🌐 Android emulator дээр ажиллуулж байвал:
  static const String baseUrl = "http://10.0.2.2:8000/api";

  // 🌐 Жинхэнэ утас дээр ажиллуулж байвал доорхыг ашиглана:
  // static const String baseUrl = "http://192.168.1.7:8000/api";
// static const String baseUrl = "http://192.168.4.10:8000/api";
  static const Map<String, String> _headers = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };


static Future<bool> toggleCompletion(
  int taskId,
  String date,
) async {
  try {
    final response = await http.post(
      Uri.parse("$baseUrl/toggle-completion/"),
      headers: _headers,
      body: jsonEncode({
        "task_id": taskId,
        "date": date,
      }),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  } catch (e) {
    debugPrint("toggleCompletion error: $e");
    return false;
  }
}
  // 🔐 LOGIN
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login/'),
        headers: _headers,
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      debugPrint("login status: ${response.statusCode}");
      debugPrint("login body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint("login error: $e");
      return null;
    }
  }
static Future<bool> deleteReminder(int id) async {
  try {
    final response = await http.delete(
      Uri.parse("$baseUrl/delete-reminder/$id/"),
      headers: _headers,
    );

    return response.statusCode == 200;
  } catch (e) {
    debugPrint("deleteReminder error: $e");
    return false;
  }
}
  // 📝 REGISTER
  static Future<Map<String, dynamic>?> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register/'),
        headers: _headers,
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      debugPrint("register status: ${response.statusCode}");
      debugPrint("register body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint("register error: $e");
      return null;
    }
  }

  // 📋 ALL TASKS
  static Future<List<Task>> getTasks(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tasks/$userId/'),
        headers: _headers,
      );

      debugPrint("getTasks status: ${response.statusCode}");
      debugPrint("getTasks body: ${response.body}");

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => Task.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint("getTasks error: $e");
      return [];
    }
  }

  // 📄 TASK DETAIL
  static Future<Task?> getTaskDetail(int taskId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tasks/detail/$taskId/'),
        headers: _headers,
      );

      debugPrint("getTaskDetail status: ${response.statusCode}");
      debugPrint("getTaskDetail body: ${response.body}");

      if (response.statusCode == 200) {
        return Task.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint("getTaskDetail error: $e");
      return null;
    }
  }

  // ➕ ADD TASK
  static Future<Map<String, dynamic>?> addTask(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tasks/'),
        headers: _headers,
        body: jsonEncode(data),
      );

      debugPrint("addTask status: ${response.statusCode}");
      debugPrint("addTask body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint("addTask error: $e");
      return null;
    }
  }

  // ✅ COMPLETE TASK
  static Future<bool> completeTask(int taskId) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/tasks/$taskId/complete/'),
        headers: _headers,
      );

      debugPrint("completeTask status: ${response.statusCode}");
      debugPrint("completeTask body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("completeTask error: $e");
      return false;
    }
  }

  // ❌ DELETE TASK
  static Future<bool> deleteTask(int taskId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/tasks/$taskId/delete/'),
        headers: _headers,
      );

      debugPrint("deleteTask status: ${response.statusCode}");
      debugPrint("deleteTask body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("deleteTask error: $e");
      return false;
    }
  }

  // 👤 USER INFO
  static Future<Map<String, dynamic>?> getUser(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/user/$userId/'),
        headers: _headers,
      );

      debugPrint("getUser status: ${response.statusCode}");
      debugPrint("getUser body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint("getUser error: $e");
      return null;
    }
  }

 // 📧 CHANGE EMAIL
static Future<Map<String, dynamic>?> changeEmail(
  int userId,
  String email,
) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/user/$userId/change-email/'),
      headers: _headers,
      body: jsonEncode({
        "email": email,
      }),
    );

    debugPrint("changeEmail status: ${response.statusCode}");
    debugPrint("changeEmail body: ${response.body}");

    final body = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {
        "success": true,
        "message": body["message"] ?? "Email амжилттай солигдлоо",
        "email": body["email"],
      };
    }

    return {
      "success": false,
      "error": body["error"] ?? "Алдаа гарлаа",
    };
  } catch (e) {
    debugPrint("changeEmail error: $e");
    return {
      "success": false,
      "error": "Сервертэй холбогдож чадсангүй",
    };
  }
}
  // 🔐 CHANGE PASSWORD
  static Future<Map<String, dynamic>?> changePassword(
    int userId,
    String oldPassword,
    String newPassword,
    String confirmPassword,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/user/$userId/change-password/'),
        headers: _headers,
        body: jsonEncode({
          "old_password": oldPassword,
          "new_password": newPassword,
          "confirm_password": confirmPassword,
        }),
      );

      debugPrint("changePassword status: ${response.statusCode}");
      debugPrint("changePassword body: ${response.body}");

      final body = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": body["message"] ?? "Нууц үг амжилттай солигдлоо",
        };
      }

      return {
        "success": false,
        "error": body["error"] ?? "Алдаа гарлаа",
      };
    } catch (e) {
      debugPrint("changePassword error: $e");
      return {
        "success": false,
        "error": "Сервертэй холбогдож чадсангүй",
      };
    }
  }
}
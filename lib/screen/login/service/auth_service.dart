import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = "http://192.168.1.39:8080";

  // 🔹 Send OTP
  static Future<bool> sendOtp(String mobile) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/send-otp"),
      body: jsonEncode({"email": mobile}),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      final body = jsonDecode(response.body);
      throw body["detail"] ?? "Failed to send OTP";
    }
  }

  // 🔹 Verify OTP + Login
  static Future<void> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/auth/login-with-otp"),
      body: jsonEncode({"mobile": mobile, "otp": otp}),
      headers: {"Content-Type": "application/json"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // 🔐 Save token in local storage (REMEMBER LOGIN)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("access_token", data["access_token"]);
      await prefs.setString("user_uuid", data["user"]["uuid"]);
      await prefs.setString("mobile", data["user"]["mobile"]);
    } else {
      final body = jsonDecode(response.body);
      throw body["detail"] ?? "Invalid OTP";
    }
  }

  // 🔹 Check login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey("access_token");
  }

  // 🔹 Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}

import 'dart:convert';

import 'package:bengkel_1/API/endpoint/endpoint.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/auth_model.dart';
import '../model/service_model.dart';

class AuthAPI {
  // Debug method untuk mengecek endpoint
  static void _debugEndpoint(String endpoint, String baseUrl) {
    print('🔗 $endpoint: $baseUrl');
  }

  // Helper method untuk mendapatkan headers
  static Map<String, String> getBaseHeaders() {
    return {"Accept": "application/json", "Content-Type": "application/json"};
  }

  // Helper method untuk mendapatkan headers dengan token
  static Future<Map<String, String>> _getHeaders() async {
    final headers = getBaseHeaders();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }

    return headers;
  }

  // ============ AUTH METHODS ============ //

  // REGISTER - CREATE
  static Future<AuthResponse> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final baseUrl = Endpoint.register;
    _debugEndpoint('REGISTER', baseUrl);

    try {
      final requestBody = {
        "name": name,
        "email": email,
        "password": password,
        "password_confirmation": password,
      };

      print('📤 Request Body: $requestBody');

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: getBaseHeaders(),
        body: json.encode(requestBody),
      );

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        return AuthResponse.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            errorData["error"] ??
            "Register gagal: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Register Error: $e');
      rethrow;
    }
  }

  // LOGIN - CREATE (Session)
  static Future<AuthResponse> loginUser({
    required String email,
    required String password,
  }) async {
    final baseUrl = Endpoint.login;
    _debugEndpoint('LOGIN', baseUrl);

    try {
      final requestBody = {"email": email, "password": password};

      print('📤 Request Body: $requestBody');

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: getBaseHeaders(),
        body: json.encode(requestBody),
      );

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return AuthResponse.fromJson(responseData);
      } else if (response.statusCode == 401) {
        throw Exception("Email atau password salah");
      } else {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            errorData["error"] ??
            "Login gagal: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Login Error: $e');
      rethrow;
    }
  }

  // GET USER PROFILE
  static Future<User> getUserProfile() async {
    final baseUrl = Endpoint.profile;
    _debugEndpoint('GET USER PROFILE', baseUrl);

    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse(baseUrl), headers: headers);

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return User.fromJson(data['data'] ?? data);
      } else {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            "Gagal mengambil profil user: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Get User Profile Error: $e');
      rethrow;
    }
  }

  // CHECK AUTH STATUS
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return token != null && token.isNotEmpty;
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
    print('✅ Logout berhasil, token dihapus');
  }

  // ============ SERVICE CRUD METHODS ============ //

  // GET ALL SERVIS - READ
  static Future<ServisResponse> getServis() async {
    final baseUrl = Endpoint.servis;
    _debugEndpoint('GET SERVIS', baseUrl);

    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse(baseUrl), headers: headers);

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return ServisResponse.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            "Gagal mengambil data servis: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Get Servis Error: $e');
      rethrow;
    }
  }

  // CREATE SERVIS - CREATE
  static Future<Servis> createServis({
    required String vehicleType,
    required String complaint,
  }) async {
    final baseUrl = Endpoint.servis;
    _debugEndpoint('CREATE SERVIS', baseUrl);

    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: headers,
        body: json.encode({
          "vehicle_type": vehicleType,
          "complaint": complaint,
        }),
      );

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return Servis.fromJson(data['data'] ?? data);
      } else {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            "Gagal membuat servis: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Create Servis Error: $e');
      rethrow;
    }
  }

  // CREATE BOOKING - CREATE
  static Future<BookingResponse> createBooking({
    required String bookingDate,
    required String vehicleType,
    required String description,
  }) async {
    final baseUrl = Endpoint.bookingServis;
    _debugEndpoint('CREATE BOOKING', baseUrl);

    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: headers,
        body: json.encode({
          "booking_date": bookingDate,
          "vehicle_type": vehicleType,
          "description": description,
        }),
      );

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        return BookingResponse.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            "Gagal membuat booking: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Create Booking Error: $e');
      rethrow;
    }
  }

  // GET RIWAYAT SERVIS - READ
  static Future<ServisResponse> getRiwayatServis() async {
    final baseUrl = Endpoint.riwayatServis;
    _debugEndpoint('GET RIWAYAT SERVIS', baseUrl);

    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse(baseUrl), headers: headers);

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return ServisResponse.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            "Gagal mengambil riwayat servis: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Get Riwayat Servis Error: $e');
      rethrow;
    }
  }

  // GET BOOKING LIST - READ
  static Future<ServisResponse> getBookingList() async {
    final baseUrl = Endpoint.bookingServis;
    _debugEndpoint('GET BOOKING LIST', baseUrl);

    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse(baseUrl), headers: headers);

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return ServisResponse.fromJson(responseData);
      } else {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            "Gagal mengambil list booking: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Get Booking List Error: $e');
      rethrow;
    }
  }

  // UPDATE SERVIS STATUS - UPDATE
  static Future<Servis> updateServisStatus({
    required int id,
    required String status,
  }) async {
    final baseUrl = Endpoint.servisStatus(id);
    _debugEndpoint('UPDATE SERVIS STATUS', baseUrl);

    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse(baseUrl),
        headers: headers,
        body: json.encode({"status": status}),
      );

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Servis.fromJson(data['data'] ?? data);
      } else {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            "Gagal update status servis: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Update Servis Status Error: $e');
      rethrow;
    }
  }

  // DELETE SERVIS - DELETE
  static Future<void> deleteServis(int id) async {
    final baseUrl = Endpoint.deleteServis(id);
    _debugEndpoint('DELETE SERVIS', baseUrl);

    try {
      final headers = await _getHeaders();
      final response = await http.delete(Uri.parse(baseUrl), headers: headers);

      print('📤 Response Status: ${response.statusCode}');
      print('📥 Response Body: ${response.body}');

      if (response.statusCode != 200 && response.statusCode != 204) {
        final errorData = json.decode(response.body);
        final errorMessage =
            errorData["message"] ??
            "Gagal menghapus servis: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Delete Servis Error: $e');
      rethrow;
    }
  }
}

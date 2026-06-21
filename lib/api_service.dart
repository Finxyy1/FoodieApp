import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http_parser/http_parser.dart';

class ApiService {
  // Untuk emulator Android:
  // final String baseUrl = "http://10.0.2.2:3000";
  // final String baseUrlNlp = "http://10.0.2.2:8000";
  // final String baseUrlFace = "http://10.0.2.2:5000";

  // Untuk HP asli satu jaringan dengan laptop:
  final String baseUrl = "http://192.168.18.39:3000";
  final String baseUrlNlp = "http://192.168.18.39:8000";
  final String baseUrlFace = "http://192.168.18.39:5000";

  // =========================
  // SIMPAN SESSION LOGIN
  // =========================
  Future<void> saveLoginSession({
    required String token,
    String? userName,
    String loginMethod = 'normal',
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('token', token);
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('login_method', loginMethod);

    if (userName != null && userName.isNotEmpty) {
      await prefs.setString('user_name', userName);
    }
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setBool('is_logged_in', true);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('is_logged_in');
    await prefs.remove('user_name');
    await prefs.remove('login_method');
  }

  // =========================
  // LOGIN FACE RECOGNITION
  // =========================
  Future<Map<String, dynamic>?> recognizeFace(File imageFile) async {
    try {
      final uri = Uri.parse('$baseUrlFace/recognize-face');

      var request = http.MultipartRequest('POST', uri);

      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 30),
          );

      final response = await http.Response.fromStream(streamedResponse);

      print('Face status: ${response.statusCode}');
      print('Face body: ${response.body}');

      if (response.statusCode != 200) {
        return null;
      }

      final data = jsonDecode(response.body);

      if (data['status'] != 'success') {
        return null;
      }

      if (data['faces'] == null || data['faces'] is! List) {
        return null;
      }

      final List faces = data['faces'];

      if (faces.isEmpty) {
        return null;
      }

      final firstFace = faces[0];

      final String name = firstFace['label']?.toString() ?? 'Unknown';

      if (name.toLowerCase() == 'unknown') {
        return null;
      }

      final dynamic rawConfidence = firstFace['confidence'];
      double confidenceValue = 0;

      if (rawConfidence is int) {
        confidenceValue = rawConfidence.toDouble();
      } else if (rawConfidence is double) {
        confidenceValue = rawConfidence;
      } else if (rawConfidence != null) {
        confidenceValue = double.tryParse(rawConfidence.toString()) ?? 0;
      }

      final String confidencePercent = confidenceValue <= 1
          ? (confidenceValue * 100).toStringAsFixed(2)
          : confidenceValue.toStringAsFixed(2);

      final String? token = data['token']?.toString();

      if (token == null || token.isEmpty) {
        print('Token dari face recognition kosong.');
        return null;
      }

      await saveLoginSession(
        token: token,
        userName: name,
        loginMethod: 'face',
      );

      return {
        'token': token,
        'name': name,
        'confidence': confidencePercent,
      };
    } catch (e) {
      print('Error during face recognition: $e');
      return null;
    }
  }

  // =========================
  // CHATBOT
  // =========================
  Future<String> askChatbot(String message) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrlNlp/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': message}),
          )
          .timeout(const Duration(seconds: 30));

      print('Chatbot status: ${response.statusCode}');
      print('Chatbot body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response'] ?? 'Tidak ada respons dari chatbot.';
      } else {
        return "Maaf, server sedang sibuk.";
      }
    } catch (e) {
      print('Error during askChatbot: $e');
      return "Gagal terhubung ke chatbot.";
    }
  }

  // =========================
  // LOGIN NORMAL
  // =========================
  Future<String?> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 30));

      print('Login status: ${response.statusCode}');
      print('Login body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];

        if (token != null) {
          await saveLoginSession(
            token: token.toString(),
            loginMethod: 'normal',
          );

          return token.toString();
        }
      }

      return null;
    } catch (e) {
      print('Error during login: $e');
      return null;
    }
  }

  // =========================
  // FETCH DATA MAKANAN
  // =========================
  Future<List> fetchMakanan() async {
    try {
      final token = await getToken();

      if (token == null || token.isEmpty) {
        print('Token tidak ditemukan, silakan login kembali.');
        return [];
      }

      final response = await http
          .get(
            Uri.parse('$baseUrl/makanan'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 30));

      print('Fetch makanan status: ${response.statusCode}');
      print('Fetch makanan body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Gagal mengambil data makanan. Status: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching makanan: $e');
      return [];
    }
  }

  // =========================
  // DELETE MAKANAN
  // =========================
  Future<bool> deleteMakanan(int id) async {
    try {
      final token = await getToken();

      if (token == null || token.isEmpty) {
        print('Token tidak ditemukan.');
        return false;
      }

      final response = await http
          .delete(
            Uri.parse('$baseUrl/makanan/$id'),
            headers: {
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      print('Delete makanan status: ${response.statusCode}');
      print('Delete makanan body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting makanan: $e');
      return false;
    }
  }

  // =========================
  // SAVE / UPDATE MAKANAN
  // =========================
  Future<bool> saveMakanan({
    required String nama,
    required String kategori,
    required String harga,
    required String deskripsi,
    File? image,
    int? id,
  }) async {
    try {
      final token = await getToken();

      if (token == null || token.isEmpty) {
        print('Token tidak ditemukan.');
        return false;
      }

      final url = Uri.parse(
        id == null ? '$baseUrl/makanan' : '$baseUrl/makanan/$id',
      );

      var request = http.MultipartRequest(
        id == null ? 'POST' : 'PUT',
        url,
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.fields['nama_makanan'] = nama;
      request.fields['kategori'] = kategori;
      request.fields['harga'] = harga;
      request.fields['deskripsi'] = deskripsi;

      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'gambar',
            image.path,
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 30),
          );

      final response = await http.Response.fromStream(streamedResponse);

      print('Save makanan status: ${response.statusCode}');
      print('Save makanan body: ${response.body}');

      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      print('Error saving makanan: $e');
      return false;
    }
  }
}
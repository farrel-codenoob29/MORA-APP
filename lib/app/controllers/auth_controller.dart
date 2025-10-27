import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import 'package:image_picker/image_picker.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http_parser/http_parser.dart';
import '../data/providers/auth_provider.dart';
import '../services/session_service.dart';
import '../data/models/user.dart';

class AuthController extends GetxController {
  final AuthProvider _provider;
  AuthController(this._provider);

  final isLoading = false.obs;
  final box = GetStorage();
  final _session = Get.find<SessionService>();
  final user = Rx<UserModel?>(null);

  final dio.Dio _client = dio.Dio(
    dio.BaseOptions(baseUrl: 'http://127.0.0.1:8000/api'),
  );

  // Ambil token dari GetStorage
  Future<String?> getToken() async => box.read('token');

  // ------------------- AUTH SECTION -------------------
  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      final token = await _provider.login(email: email, password: password);
      await _session.saveToken(token);
      await fetchMe();
      Get.offAllNamed('/home');
    } on dio.DioException catch (e) {
      final msg =
          e.response?.data?['message']?.toString() ?? e.message ?? 'Login gagal';
      Get.snackbar('Login Gagal', msg,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      await _provider.register(data);
      Get.snackbar('Registrasi Berhasil', 'Silakan login terlebih dahulu',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white);
      Get.offAllNamed('/login');
    } on dio.DioException catch (e) {
      final msg = e.response?.data?['message']?.toString() ?? 'Registrasi gagal';
      final errors = e.response?.data?['errors'];
      if (errors != null && errors is Map) {
        final messages = errors.entries
            .map((entry) =>
                entry.value is List ? entry.value.join(', ') : entry.value.toString())
            .join('\n');
        Get.snackbar('Validasi Gagal', messages,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade600,
            colorText: Colors.white,
            margin: const EdgeInsets.all(12),
            borderRadius: 8);
      } else {
        Get.snackbar('Registrasi Gagal', msg,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade600,
            colorText: Colors.white);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMe() async {
    try {
      final me = await _provider.me();
      user.value = me;
      _session.user.value = me;
    } on dio.DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _session.clear();
        Get.offAllNamed('/login');
      }
    }
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _provider.logout();
    } catch (_) {
      // fallback clear session
    } finally {
      Get.offAllNamed('/login');
      isLoading.value = false;
    }
  }

  // ------------------- PROFILE PICTURE SECTION -------------------
  Future<void> uploadProfilePicture() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      // tampilkan loading indicator
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final bytes = await picked.readAsBytes();

      final formData = dio.FormData.fromMap({
        'profile_picture': dio.MultipartFile.fromBytes(
          bytes,
          filename: picked.name,
          contentType: MediaType('image', 'jpeg')
          ),
      });

      final token = await getToken();
      await _client.post(
        '/auth/profile-picture',
        data: formData,
        options: dio.Options(headers: {'Authorization': 'Bearer $token'}),
      );

      await fetchMe();

      Get.back(); 
      Get.snackbar('Sukses', 'Foto profil berhasil diperbarui',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white);

      await fetchMe();
    } on dio.DioException catch (e) {
      Get.back();
      debugPrint('UPLOAD ERROR: ${e.response?.data}');
      Get.snackbar(
        'Gagal', 
        e.response?.data?['message'] ?? 'Tidak dapat mengunggah foto profil',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white);
    } catch (e) {
      Get.back();
      debugPrint('UPLOAD FAILED: $e');
      Get.snackbar('Gagal', 'Tidak dapat mengunggah foto profil',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white);
    }
  }

  Future<void> deleteProfilePicture() async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final token = await getToken();
      await _client.delete(
        '/auth/profile-picture',
        options: dio.Options(headers: {'Authorization': 'Bearer $token'}),
      );

      Get.back();
      Get.snackbar('Berhasil 🗑️', 'Foto profil dihapus dan diganti ke default',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white);

      await fetchMe();
    } catch (e) {
      Get.back();
      Get.snackbar('Gagal 😞', 'Tidak dapat menghapus foto profil',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white);
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final token = await getToken();
      await _client.put(
        '/auth/me/update',
        data: data,
        options: dio.Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      await fetchMe();

      Get.back();
      Get.snackbar(
        'Sukses',
        'Profil berhasil diperbarui',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade600,
        colorText: Colors.white,
      );
    } on dio.DioException catch (e) {
      Get.back();
      
      dynamic message = e.response?.data?['message'];
      dynamic errors = e.response?.data?['errors'];

      String displayMessage = 'Gagal memperbarui profil';

      if (errors != null && errors is Map) {
        displayMessage = errors.entries
          .map((entry) {
            final val = entry.value is List
              ? (entry.value as List).join(', ')
              : entry.value.toString();
            return '- $val';
          })
          .join('\n');
      } else if (message is Map) {
        displayMessage = message.entries
            .map((entry) {
              final val = entry.value is List
                ? (entry.value as List).join(', ')
                : entry.value.toString();
              return '- $val';
            })
            .join('\n');
      } else if (message is String) {
        displayMessage = message;
      }

      Get.snackbar(
        'Gagal memperbarui profile',
        displayMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 8,
      );

      rethrow;
    } catch (e) {
      Get.back();
      Get.snackbar(
        'Ada kesalahan',
        'Terjadi kesalahan tidak terduga',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 8,
      );
    }
  }
}

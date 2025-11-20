import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

class AuthController extends GetxController {
  final SupabaseClient _client = Supabase.instance.client;

  Rx<UserModel?> user = Rx<UserModel?>(null);
  RxBool isLoading = false.obs;

  Future<bool> login(String email, String password) async {
    try {
      isLoading.value = true;

      final res = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (res.session != null && res.user != null) {
        final u = res.user!;
        user.value = UserModel(
          uid: u.id,
          email: u.email ?? '',
          name: (u.userMetadata?['full_name'] ?? '').toString(),
          role: (u.userMetadata?['role'] ?? 'user').toString(),
        );

        // TODO (opsional): simpan user ke Hive untuk session lokal

        return true;
      }

      return false;
    } catch (e) {
      Get.snackbar('Login gagal', 'Periksa email dan password kamu.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register(String email, String password, {String? name}) async {
    try {
      isLoading.value = true;

      final res = await _client.auth.signUp(
        email: email,
        password: password,
      );

      if (res.user != null) {
        // Optional: create profile row in your `profiles` table here
        return true;
      }

      return false;
    } catch (e) {
      Get.snackbar('Pendaftaran gagal', 'Tidak bisa mendaftar saat ini.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _client.auth.signOut();
    user.value = null;
    // TODO (opsional): bersihkan Hive box user
  }
}

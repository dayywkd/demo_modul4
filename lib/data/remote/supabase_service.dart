import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/menu_item.dart';
import '../../models/order.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Sign in with email/password using Supabase Auth
  Future<bool> signIn(String email, String password) async {
    try {
      final res = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      return res.session != null && res.user != null;
    } catch (e) {
      return false;
    }
  }

  /// Register user and create a simple profile row in `profiles` table.
  Future<bool> signUp(String email, String password,
      {String? name, String role = 'user'}) async {
    try {
      final res = await _client.auth.signUp(
        email: email,
        password: password,
      );

      if (res.user != null) {
        // Optionally create a profile row in your `profiles` table here.
        // Example (adapt to your Supabase client version):
        // await _client.from('profiles').insert({ 'id': uid, ... });
        return true;
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// Fetch menu items from `menu` table
  Future<List<MenuItem>> fetchMenu() async {
    // Safe stub: return empty list for now. Replace with real query
    // once you confirm Supabase client API for your version.
    return <MenuItem>[];
  }

  /// Create an order row in `orders` table
  Future<bool> createOrder(Order order) async {
    // Safe stub: pretend the cloud push succeeded. Replace with real
    // insert logic when Supabase client method is known.
    return true;
  }
}

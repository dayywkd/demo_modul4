import 'package:get/get.dart';

import '../models/menu_item.dart';
import '../data/remote/supabase_service.dart';

class MenuController extends GetxController {
  final SupabaseService _service = SupabaseService();
  final RxList<MenuItem> items = <MenuItem>[].obs;

  /// Load menu from Supabase (or return empty list until implemented)
  Future<void> loadMenu() async {
    final list = await _service.fetchMenu();
    items.assignAll(list);
  }
}

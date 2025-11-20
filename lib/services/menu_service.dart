import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../data/remote/supabase_service.dart';

class MenuService with ChangeNotifier {
  final SupabaseService _service = SupabaseService();
  List<MenuItem> _menuItems = [];
  bool _isLoading = false;
  String _selectedCategory = 'All';

  List<MenuItem> get menuItems => _menuItems;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;

  List<String> get categories {
    Set<String> categories = {'All'};
    for (var item in _menuItems) {
      categories.add(item.category);
    }
    return categories.toList();
  }

  List<MenuItem> get filteredItems {
    if (_selectedCategory == 'All') {
      return _menuItems;
    }
    return _menuItems
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  MenuService() {
    loadMenuItems();
  }

  Future<void> loadMenuItems() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Use SupabaseService.fetchMenu() (currently returns empty list stub)
      _menuItems = await _service.fetchMenu();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error loading menu items: $e');
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> addMenuItem(MenuItem item) async {
    try {
      // Not yet implemented: call Supabase to add. For now, operate locally.
      _menuItems.add(item);
      notifyListeners();
    } catch (e) {
      print('Error adding menu item: $e');
    }
  }

  Future<void> updateMenuItem(MenuItem item) async {
    try {
      final idx = _menuItems.indexWhere((m) => m.id == item.id);
      if (idx >= 0) _menuItems[idx] = item;
      notifyListeners();
    } catch (e) {
      print('Error updating menu item: $e');
    }
  }

  Future<void> deleteMenuItem(String id) async {
    try {
      _menuItems.removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e) {
      print('Error deleting menu item: $e');
    }
  }
}

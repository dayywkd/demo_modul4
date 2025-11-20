import 'package:hive/hive.dart';

import '../../models/user_model.dart';
import '../../models/order.dart';

class HiveServices {
  /// Initialize boxes required by the app. Call once at app startup.
  static Future<void> init() async {
    // Open boxes used by the app. If already open, Hive returns existing.
    await Hive.openBox<UserModel>('user_box');
    await Hive.openBox<Order>('orders_box');
    // Box for pending orders (queued while offline)
    await Hive.openBox<Order>('pending_orders_box');
  }

  // --- User helpers ---
  static Box<UserModel> get _userBox => Hive.box<UserModel>('user_box');

  static Future<void> saveUser(UserModel user) async {
    await _userBox.put('current_user', user);
  }

  static UserModel? getUser() {
    return _userBox.get('current_user');
  }

  static Future<void> clearUser() async {
    await _userBox.delete('current_user');
  }

  // --- Orders helpers ---
  static Box<Order> get _ordersBox => Hive.box<Order>('orders_box');

  static Future<void> saveOrder(Order order) async {
    await _ordersBox.put(order.id, order);
  }

  static List<Order> getOrders() {
    return _ordersBox.values.toList();
  }

  // --- Pending orders (offline queue) ---
  static Box<Order> get _pendingBox => Hive.box<Order>('pending_orders_box');

  static Future<void> savePendingOrder(Order order) async {
    await _pendingBox.put(order.id, order);
  }

  static List<Order> getPendingOrders() {
    return _pendingBox.values.toList();
  }

  static Future<void> removePendingOrder(String id) async {
    await _pendingBox.delete(id);
  }
}

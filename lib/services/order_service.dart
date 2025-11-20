import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/cart_item.dart';
import '../data/remote/supabase_service.dart';
import '../data/local/hive_services.dart';

class OrderService with ChangeNotifier {
  final SupabaseService _service = SupabaseService();
  List<Order> _orders = [];
  List<CartItem> _cartItems = [];
  bool _isLoading = false;

  List<Order> get orders => _orders;
  List<CartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  double get cartTotal =>
      _cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  OrderService() {
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      _isLoading = true;
      notifyListeners();

      // Load from local Hive box for now
      _orders = HiveServices.getOrders();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('Error loading orders: $e');
    }
  }

  void addToCart(CartItem item) {
    final existingIndex = _cartItems.indexWhere(
      (cartItem) => cartItem.menuItem.id == item.menuItem.id,
    );

    if (existingIndex >= 0) {
      _cartItems[existingIndex].quantity += item.quantity;
    } else {
      _cartItems.add(item);
    }
    notifyListeners();
  }

  void removeFromCart(String menuItemId) {
    _cartItems.removeWhere((item) => item.menuItem.id == menuItemId);
    notifyListeners();
  }

  void updateCartItemQuantity(String menuItemId, int quantity) {
    final index =
        _cartItems.indexWhere((item) => item.menuItem.id == menuItemId);
    if (index >= 0) {
      if (quantity <= 0) {
        _cartItems.removeAt(index);
      } else {
        _cartItems[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  Future<void> createOrder({
    required String paymentMethod,
    required String? customerName,
  }) async {
    try {
      if (_cartItems.isEmpty) return;

      final order = Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        items: List.from(_cartItems),
        totalAmount: cartTotal,
        orderTime: DateTime.now(),
        status: 'completed',
        paymentMethod: paymentMethod,
        customerName: customerName,
      );

      // Save locally and attempt cloud push via SupabaseService stub
      await HiveServices.saveOrder(order);
      await _service.createOrder(order);

      clearCart();
      await loadOrders();
    } catch (e) {
      print('Error creating order: $e');
    }
  }

  List<Order> getTodayOrders() {
    final today = DateTime.now();
    return _orders.where((order) {
      return order.orderTime.year == today.year &&
          order.orderTime.month == today.month &&
          order.orderTime.day == today.day;
    }).toList();
  }

  double getTodayRevenue() {
    return getTodayOrders().fold(0, (sum, order) => sum + order.totalAmount);
  }
}

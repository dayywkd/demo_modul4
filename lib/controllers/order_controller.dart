import 'dart:async';

import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../data/local/hive_services.dart';
import '../data/remote/supabase_service.dart';

class OrderController extends GetxController {
  final RxList<CartItem> cartItems = <CartItem>[].obs;
  final SupabaseService _service = SupabaseService();
  StreamSubscription<ConnectivityResult>? _connectivitySub;

  double get total => cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  // Compatibility helpers used by existing UI (order_service style)
  double get cartTotal => total;

  void addCartItem(CartItem item) {
    addToCart(item.menuItem, quantity: item.quantity, notes: item.notes);
  }

  void removeFromCart(String menuItemId) {
    final idx = cartItems.indexWhere((c) => c.menuItem.id == menuItemId);
    if (idx >= 0) {
      cartItems.removeAt(idx);
    }
  }

  void updateCartItemQuantity(String menuItemId, int quantity) {
    final idx = cartItems.indexWhere((c) => c.menuItem.id == menuItemId);
    if (idx >= 0) {
      if (quantity <= 0) {
        cartItems.removeAt(idx);
      } else {
        cartItems[idx].quantity = quantity;
      }
      cartItems.refresh();
    }
  }

  void clearCart() {
    cartItems.clear();
  }

  void addToCart(MenuItem menuItem, {int quantity = 1, String? notes}) {
    final idx = cartItems
        .indexWhere((c) => c.menuItem.id == menuItem.id && c.notes == notes);
    if (idx >= 0) {
      cartItems[idx].quantity += quantity;
      cartItems.refresh();
      return;
    }

    cartItems
        .add(CartItem(menuItem: menuItem, quantity: quantity, notes: notes));
  }

  @override
  void onInit() {
    super.onInit();
    // Listen for connectivity changes and try to sync when online
    _connectivitySub = Connectivity().onConnectivityChanged.listen((result) {
      if (result == ConnectivityResult.wifi ||
          result == ConnectivityResult.mobile) {
        syncPendingOrders();
      }
    });
  }

  @override
  void onClose() {
    _connectivitySub?.cancel();
    super.onClose();
  }

  void updateQuantity(int index, int quantity) {
    if (index < 0 || index >= cartItems.length) return;
    cartItems[index].quantity = quantity;
    if (cartItems[index].quantity <= 0) cartItems.removeAt(index);
    cartItems.refresh();
  }

  void removeAt(int index) {
    if (index < 0 || index >= cartItems.length) return;
    cartItems.removeAt(index);
  }

  Future<bool> checkout(
      {String? customerName, String paymentMethod = 'cash'}) async {
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      items: cartItems.toList(),
      totalAmount: total,
      orderTime: DateTime.now(),
      status: 'completed',
      paymentMethod: paymentMethod,
      customerName: customerName,
    );

    // Try to send to cloud (Supabase). Current implementation of
    // `createOrder` is a safe stub — replace with real DB call when ready.
    final ok = await _service.createOrder(order);

    if (ok) {
      // persist locally as record
      await HiveServices.saveOrder(order);
      cartItems.clear();
      return true;
    }

    // If cloud push failed, save to pending queue for later sync.
    await HiveServices.savePendingOrder(order);
    cartItems.clear();
    return false;
  }

  /// Try to sync pending orders saved locally while offline.
  Future<void> syncPendingOrders() async {
    final pending = HiveServices.getPendingOrders();
    for (final order in pending) {
      final ok = await _service.createOrder(order);
      if (ok) {
        // on success remove from pending and also save to main orders box
        await HiveServices.removePendingOrder(order.id);
        await HiveServices.saveOrder(order);
      }
    }
  }
}

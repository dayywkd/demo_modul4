import 'package:hive/hive.dart';
import 'menu_item.dart';

part 'cart_item.g.dart';

@HiveType(typeId: 2)
class CartItem {
  @HiveField(0)
  final MenuItem menuItem;

  @HiveField(1)
  int quantity;

  @HiveField(2)
  String? notes;

  CartItem({
    required this.menuItem,
    required this.quantity,
    this.notes,
  });

  double get totalPrice => menuItem.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'menuItem': menuItem.toMap(),
      'quantity': quantity,
      'notes': notes,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      menuItem: MenuItem.fromMap(
        map['menuItem'] ?? <String, dynamic>{},
      ),
      quantity: map['quantity'] ?? 1,
      notes: map['notes'],
    );
  }
}

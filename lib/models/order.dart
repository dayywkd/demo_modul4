import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import 'cart_item.dart';

part 'order.g.dart';

@HiveType(typeId: 3) // pastikan unik dengan model lain
class Order {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final List<CartItem> items;

  @HiveField(2)
  final double totalAmount;

  @HiveField(3)
  final DateTime orderTime;

  @HiveField(4)
  final String status;

  @HiveField(5)
  final String? paymentMethod;

  @HiveField(6)
  final String? customerName;

  Order({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.orderTime,
    required this.status,
    this.paymentMethod,
    this.customerName,
  });

  String get formattedTime => DateFormat('dd/MM/yyyy HH:mm').format(orderTime);
  String get formattedDate => DateFormat('dd/MM/yyyy').format(orderTime);

  /// Dipakai untuk kirim ke Supabase / API
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'items': items.map((item) => item.toMap()).toList(),
      'total_amount': totalAmount,
      'order_time': orderTime.toIso8601String(),
      'status': status,
      'payment_method': paymentMethod,
      'customer_name': customerName,
    };
  }

  /// Dipakai untuk baca dari Supabase / JSON
  factory Order.fromMap(Map<String, dynamic> map) {
    final rawItems = (map['items'] ?? []) as List;

    return Order(
      id: map['id'] ?? '',
      items: rawItems
          .map(
            (item) => CartItem.fromMap(item as Map<String, dynamic>),
          )
          .toList(),
      totalAmount:
          (map['total_amount'] ?? map['totalAmount'] ?? 0).toDouble(),
      orderTime: _parseOrderTime(map['order_time'] ?? map['orderTime']),
      status: map['status'] ?? 'pending',
      paymentMethod:
          map['payment_method'] ?? map['paymentMethod'],
      customerName:
          map['customer_name'] ?? map['customerName'],
    );
  }

  // Biar fleksibel: bisa baca millis, string ISO, atau DateTime langsung
  static DateTime _parseOrderTime(dynamic raw) {
    if (raw == null) return DateTime.now();

    if (raw is int) {
      // millisSinceEpoch seperti kode kamu yang lama
      return DateTime.fromMillisecondsSinceEpoch(raw);
    }

    if (raw is String && raw.isNotEmpty) {
      return DateTime.tryParse(raw) ?? DateTime.now();
    }

    if (raw is DateTime) return raw;

    return DateTime.now();
  }
}

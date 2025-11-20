import 'package:hive/hive.dart';

part 'menu_item.g.dart'; // penting untuk Hive

@HiveType(typeId: 1) // pastikan unik, CartItem tadi pakai 2
class MenuItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final double price;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final String imageUrl;

  @HiveField(6)
  final bool isAvailable;

  MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.isAvailable,
  });

  /// Dipakai untuk kirim ke Supabase (atau API lain)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'image_url': imageUrl,   // kalau di Supabase kolomnya snake_case
      'is_available': isAvailable,
    };
  }

  /// Dipakai untuk baca dari Supabase (row -> MenuItem)
  factory MenuItem.fromMap(Map<String, dynamic> map) {
    return MenuItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      imageUrl: map['image_url'] ?? map['imageUrl'] ?? '',
      isAvailable: map['is_available'] ?? map['isAvailable'] ?? true,
    );
  }
}

class AppConstants {
  // Colors
  static const primaryColor = 0xFF8B4513;
  static const primaryDarkColor = 0xFF654321;
  static const primaryLightColor = 0xFFCD853F;
  static const creamColor = 0xFFF5F5DC;
  static const lightCreamColor = 0xFFFAF0E6;

  // Text Styles
  static const String fontFamily = 'Poppins';

  // Assets
  static const String logoPath = 'assets/images/logo.png';
  static const String placeholderPath = 'assets/images/coffee_placeholder.png';

  // Categories
  static const List<String> menuCategories = [
    'All',
    'Coffee',
    'Tea',
    'Snack',
    'Dessert',
    'Main Course',
    'Beverage'
  ];

  // Payment Methods
  static const List<Map<String, dynamic>> paymentMethods = [
    {'value': 'cash', 'label': 'Tunai', 'icon': 'money'},
    {'value': 'qris', 'label': 'QRIS', 'icon': 'qr_code'},
    {'value': 'debit', 'label': 'Kartu Debit', 'icon': 'credit_card'},
    {'value': 'credit', 'label': 'Kartu Kredit', 'icon': 'credit_score'},
  ];
}

class FirestoreCollections {
  static const users = 'users';
  static const menuItems = 'menu_items';
  static const orders = 'orders';
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models/user_model.dart';
import 'models/menu_item.dart';
import 'models/cart_item.dart';
import 'models/order.dart';
import 'controllers/auth_controller.dart';
import 'controllers/order_controller.dart';
import 'screens/login_screen.dart';
import 'data/local/hive_services.dart';
import 'data/local/theme_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init Hive
  await Hive.initFlutter();
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(MenuItemAdapter());
  Hive.registerAdapter(CartItemAdapter());
  Hive.registerAdapter(OrderAdapter());
  // Initialize local boxes (opens `user_box`, `orders_box`, `pending_orders_box`)
  await HiveServices.init();

  // Init Supabase (ganti dengan URL & anon key punyamu)
  await Supabase.initialize(
    url: 'https://YOUR_PROJECT_ID.supabase.co',
    anonKey: 'YOUR_SUPABASE_ANON_KEY',
  );

  // Init local helper services (theme prefs)
  await ThemeService.init();

  // Daftarkan controller global
  Get.put(AuthController());
  Get.put(OrderController());

  // Try to sync any pending orders saved while offline
  await Get.find<OrderController>().syncPendingOrders();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Café Delicia',
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF8B4513),
          onPrimary: Colors.white,
          primaryContainer: Color(0xFF654321),
          secondary: Color(0xFFCD853F),
          onSecondary: Colors.white,
          secondaryContainer: Color(0xFFF5F5DC),
          background: Color(0xFFFAF0E6),
          surface: Color(0xFFFFFFFF),
        ),
        scaffoldBackgroundColor: const Color(0xFFFAF0E6),
        fontFamily: 'Poppins',
        textTheme: TextTheme(
          headlineLarge: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF8B4513),
          ),
          headlineMedium: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Color(0xFF654321),
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: Colors.brown[800],
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Colors.brown[700],
          ),
        ),
        // cardTheme removed to avoid CardTheme/CardThemeData mismatch on some SDK versions
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF8B4513)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF654321), width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

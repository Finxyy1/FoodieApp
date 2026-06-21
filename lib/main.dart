import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dashboard_page.dart';
import 'login_page.dart';

Future<void> main() async {
  // Pastikan inisialisasi Flutter sudah siap
  WidgetsFlutterBinding.ensureInitialized();

  // Ambil data token dari SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final String? token = prefs.getString('token');

  // Jalankan aplikasi dengan membawa informasi status login
  runApp(FoodieApp(isLoggedIn: token != null));
}

class FoodieApp extends StatelessWidget {
  final bool isLoggedIn;

  const FoodieApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoodieApp - Kuliner Nusantara',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Tema modern food app: warm orange palette
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B35),
          surface: const Color(0xFFFFF8F0),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8F0),
        useMaterial3: true,
        fontFamily: 'Roboto',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontWeight: FontWeight.w500),
          bodyMedium: TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
      // Rute awal diarahkan ke halaman login atau dashboard berdasarkan status token
      initialRoute: isLoggedIn ? '/dashboard' : '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/dashboard': (context) => const DashboardPage(),
      },
    );
  }
}
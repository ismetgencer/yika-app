import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Sayfalar
import 'splash_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'main_wrapper.dart';
import 'schedule_screen.dart';
import 'order_detail_screen.dart';
import 'cart_screen.dart'; // YENİ EKLENEN SEPET SAYFASI

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Motoru hazırla
  
  // Firebase'i başlat
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const YikaApp());
}

class YikaApp extends StatelessWidget {
  const YikaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'YIKA',
      themeMode: ThemeMode.system, // Telefonun kendi ayarına (Koyu/Açık) uyar
      
      // --- AÇIK TEMA (LIGHT MODE) ---
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8F9FC),
        primaryColor: const Color(0xFF135BEC),
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF135BEC),
          brightness: Brightness.light,
        ),
      ),
      
      // --- KOYU TEMA (DARK MODE) ---
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101622),
        primaryColor: const Color(0xFF135BEC),
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF135BEC),
          brightness: Brightness.dark,
        ),
      ),
      
      // --- SAYFA YÖNLENDİRMELERİ (ROTES) ---
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const MainWrapper(), 
        '/schedule': (context) => const SchedulePickupScreen(),
        '/order_detail': (context) => const OrderDetailScreen(),
        '/cart': (context) => const CartScreen(), // YENİ EKLENDİ
      },
    );
  }
}
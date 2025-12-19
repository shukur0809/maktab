import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'pages/login_page.dart';
import 'pages/ishchi/ishchi_page.dart';
import 'pages/oqituvchi/oqituvchi_page.dart';
import 'pages/direktor/direktor_page.dart';
import 'pages/boshliq/boshliq_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // System UI sozlamalari
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Intl locale initialization (O'zbek tili uchun)
  await initializeDateFormatting('uz_UZ', null);
  await initializeDateFormatting('en_US', null);

  // Supabase initialize
  await SupabaseConfig.initialize();

  // SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Maktab Boshqaruv Tizimi',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2575FC),
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
        ),
        cardTheme: CardThemeData(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: _buildHomePage(authState),
    );
  }

  Widget _buildHomePage(AuthState authState) {
    if (!authState.isAuthenticated) {
      return const LoginPage();
    }

    switch (authState.role) {
      case 'employee':
        return const IshchiPage();
      case 'teacher':
        return const OqituvchiPage();
      case 'director':
        return const DirektorPage();
      case 'admin':
        return const BoshliqPage();
      default:
        return const LoginPage();
    }
  }
}
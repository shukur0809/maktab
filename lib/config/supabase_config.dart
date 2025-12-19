import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  // BU YERGA O'Z SUPABASE CREDENTIALS LARINI KIRITING
  static const String supabaseUrl = 'https://bekibkfswdljsxwvcldg.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJla2lia2Zzd2RsanN4d3ZjbGRnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQxMzM0MjksImV4cCI6MjA3OTcwOTQyOX0.LY4Yq5109c1eWSGIuKOafgljR5aDlpQ7Ac1zI0Q4n04';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}

// Global accessor
final supabase = SupabaseConfig.client;
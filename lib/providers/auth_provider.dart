import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:non/config/supabase_config.dart';
import 'package:non/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

// SharedPreferences Provider
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

// Auth State
class AuthState {
  final bool isLoading;
  final UserModel? user;
  final String? error;

  AuthState({
    this.isLoading = false,
    this.user,
    this.error,
  });

  bool get isAuthenticated => user != null;
  String? get role => user?.role;

  AuthState copyWith({
    bool? isLoading,
    UserModel? user,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error,
    );
  }

  AuthState clearError() {
    return AuthState(
      isLoading: isLoading,
      user: user,
      error: null,
    );
  }
}

// Auth Controller
class AuthController extends StateNotifier<AuthState> {
  final SharedPreferences prefs;

  AuthController(this.prefs) : super(AuthState()) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final userId = prefs.getString('user_id');
    if (userId != null) {
      try {
        final response = await supabase
            .from('users')
            .select('''
              *,
              branches:branch_id (name)
            ''')
            .eq('id', userId)
            .single();

        final userData = Map<String, dynamic>.from(response);
        if (userData['branches'] != null) {
          userData['branch_name'] = userData['branches']['name'];
        }

        state = state.copyWith(user: UserModel.fromJson(userData));
      } catch (e) {
        await prefs.remove('user_id');
      }
    }
  }

  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // 1. Userni topish
      final response = await supabase
          .from('users')
          .select('''
            *,
            branches:branch_id (name)
          ''')
          .eq('username', username.toLowerCase())
          .eq('status', 'active')
          .maybeSingle();

      if (response == null) {
        throw Exception('Foydalanuvchi topilmadi yoki faol emas');
      }

      final userData = Map<String, dynamic>.from(response);

      // 2. Parolni tekshirish
      final storedPassword = userData['password_hash'] ?? userData['temp_password'];
      if (storedPassword == null || storedPassword != password) {
        throw Exception('Parol noto\'g\'ri');
      }

      // 3. Branch nomini qo'shish
      if (userData['branches'] != null) {
        userData['branch_name'] = userData['branches']['name'];
      }

      // 4. Last login yangilash
      await supabase
          .from('users')
          .update({'last_login_at': DateTime.now().toIso8601String()})
          .eq('id', userData['id']);

      userData['last_login_at'] = DateTime.now().toIso8601String();

      // 5. UserModel yaratish
      final user = UserModel.fromJson(userData);

      // 6. Local storage ga saqlash
      await prefs.setString('user_id', user.id);

      state = state.copyWith(isLoading: false, user: user);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> logout() async {
    await prefs.remove('user_id');
    state = AuthState();
  }

  void clearError() {
    state = state.clearError();
  }
}

// Global Provider
final authProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthController(prefs);
});
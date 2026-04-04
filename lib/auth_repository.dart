import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Sign up with email and password
  Future<AuthResponse> signUp(String email, String password) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );
    return response;
  }

  // Create user profile after signup
  Future<void> createProfile({
    required String userId,
    required String fullName,
    required String mobile,
    required bool isProjectProponent,
    required bool hasCompletedKYC,
  }) async {
    await _supabase.from('users').upsert({
      'id': userId,
      'name': fullName,
      'email': _supabase.auth.currentUser?.email ?? '',
      'role': isProjectProponent ? 'Project Proponent' : 'Trader',
      'kyc_status': hasCompletedKYC ? 'Done' : 'Pending',
      'credits': 1000,
      'additional_data': {
        'mobile': mobile,
      },
    });
  }

  // Sign in with email and password
  Future<AuthResponse> signIn(String email, String password) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response;
  }

  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Get current user
  User? getCurrentUser() {
    return _supabase.auth.currentUser;
  }

  // Stream of auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}

import '../supabase/supabase_client.dart';

class AuthRepository {
  final _client = SupabaseClientManager.client;

  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signUp(String email, String password) async {
    await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  bool isLoggedIn() {
    return _client.auth.currentUser != null;
  }
}

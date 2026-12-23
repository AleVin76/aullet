import 'package:supabase_flutter/supabase_flutter.dart';

/// Unico punto di contatto con Supabase Auth.
class AuthService {
  final _supabase = Supabase.instance.client;

  /// Registra un utente via email/password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    return _supabase.auth.signUp(email: email, password: password);
  }

  /// Esegue login via email/password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _supabase.auth.signInWithPassword(email: email, password: password);
  }

  /// Esegue logout
  Future<void> signOut() {
    return _supabase.auth.signOut();
  }

  /// Restituisce l'utente attualmente loggato, o null
  User? get currentUser => _supabase.auth.currentUser;
}

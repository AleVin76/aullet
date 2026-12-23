import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // per AuthException

import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final _authService = AuthService();

  bool _isLoading = false;
  String? _errorMessage;

  //* parametro booleano per verificare lo stato dell'utente loggato
  bool _isLoggedIn = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _isLoggedIn;
  String? get currentEmail => _authService.currentUser?.email;

  //* costruttore: controllo automatico dell'utente loggato
  AuthViewModel() {
    checkCurrentUser();
  }

  /// Controlla se c'è già un utente loggato in Supabase (sessione salvata)
  void checkCurrentUser() {
    _isLoggedIn = _authService.currentUser != null;
    notifyListeners();
  }

  Future<void> register(String email, String password) async {
    _setLoading(true);
    try {
      final res = await _authService.signUp(
        email: email.trim(),
        password: password,
      );
      if (res.session == null) {
        // succede se su Supabase la conferma email è ancora attiva
        _isLoggedIn = false;
        _errorMessage =
            'Registrazione effettuata: conferma la mail oppure disattiva '
            '"Confirm email" su Supabase.';
      } else {
        _isLoggedIn = true;
      }
    } on AuthException catch (error) {
      _errorMessage = error.message;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      await _authService.signIn(email: email.trim(), password: password);
      _isLoggedIn = true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      await _authService.signOut();
    } catch (_) {
      // anche se la chiamata di rete fallisce la sessione locale viene rimossa
    }
    _isLoggedIn = false;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    // Reset errore quando ricomincia il loading
    if (value) _errorMessage = null;
    notifyListeners();
  }
}

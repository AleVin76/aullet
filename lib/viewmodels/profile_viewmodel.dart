import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile.dart';
import '../repositories/profile_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  final _repo = ProfileRepository();
  final _picker = ImagePicker();

  Profile? _profile;
  bool _isLoading = false;
  bool _isUploading = false;
  String? _error;
  String? _info;

  Profile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isUploading => _isUploading;
  String? get errorMessage => _error;
  String? get infoMessage => _info;

  User get _user {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) throw Exception('Utente non autenticato');
    return user;
  }

  //* Carica il profilo dell'utente corrente (se non esiste lo crea)
  Future<void> loadProfile() async {
    _setLoading(true);
    try {
      final user = _user;
      _profile = await _repo.fetchProfile(user.id);
      // * Se non esiste, creane uno di default
      if (_profile == null) {
        await _repo.createProfile(
          Profile(
            id: '', //! Supabase genera id automaticamente
            userId: user.id,
            displayName: (user.email ?? 'utente').split('@')[0],
          ),
        );
        _profile = await _repo.fetchProfile(user.id);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  //* Aggiorna il nome visualizzato
  Future<void> updateDisplayName(String name) async {
    if (_profile == null) return;
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      _error = 'Il nome non può essere vuoto';
      notifyListeners();
      return;
    }
    _setLoading(true);
    try {
      _profile!.displayName = trimmed;
      await _repo.updateProfile(_profile!);
      _info = 'Profilo aggiornato';
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  //* Sceglie un'immagine dalla galleria, la carica nel bucket e
  //* aggiorna avatar_url nel profilo
  Future<void> pickAndUploadAvatar() async {
    if (_profile == null || _isUploading) return;
    _error = null;
    _info = null;
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 80,
      );
      if (picked == null) return; // l'utente ha annullato

      _isUploading = true;
      notifyListeners();

      final bytes = await picked.readAsBytes();
      final name = picked.name;
      final ext = name.contains('.') ? name.split('.').last : 'jpg';

      final url = await _repo.uploadAvatar(
        userId: _user.id,
        bytes: bytes,
        extension: ext,
      );
      _profile!.avatarUrl = url;
      await _repo.updateProfile(_profile!);
      _info = 'Avatar aggiornato';
    } catch (e) {
      _error = e.toString();
    } finally {
      _isUploading = false;
      notifyListeners();
    }
  }

  /// Svuota lo stato (usato al logout)
  void clear() {
    _profile = null;
    _error = null;
    _info = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) {
      _error = null;
      _info = null;
    }
    notifyListeners();
  }
}

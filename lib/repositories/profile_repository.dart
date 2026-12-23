import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile.dart';

class ProfileRepository {
  /// Nome del bucket di Supabase Storage che contiene gli avatar.
  static const avatarBucket = 'image';

  final _client = Supabase.instance.client;

  /// Restituisce il profilo dell'utente, o null se non esiste
  Future<Profile?> fetchProfile(String userId) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('user_id', userId)
        .maybeSingle(); // zero o un record

    if (data == null) return null;
    return Profile.fromMap(data);
  }

  /// Inserisce un nuovo profilo
  Future<void> createProfile(Profile profile) async {
    await _client.from('profiles').insert(profile.toMap());
  }

  /// Aggiorna il profilo esistente
  Future<void> updateProfile(Profile profile) async {
    await _client
        .from('profiles')
        .update(profile.toMap())
        .eq('user_id', profile.userId);
  }

  /// Carica l'immagine nel bucket e restituisce l'URL pubblico.
  /// Il file viene salvato in `<userId>/avatar_<timestamp>.<ext>` così che
  /// le policy dello storage possano limitare ogni utente alla sua cartella.
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String extension,
  }) async {
    final ext = extension.isEmpty ? 'jpg' : extension.toLowerCase();
    final path = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _client.storage
        .from(avatarBucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
          ),
        );
    return _client.storage.from(avatarBucket).getPublicUrl(path);
  }
}

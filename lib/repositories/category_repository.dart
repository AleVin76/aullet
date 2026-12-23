import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/category.dart';

class CategoryRepository {
  final _client = Supabase.instance.client;

  /// Restituisce tutte le categorie ordinate per nome
  Future<List<Category>> fetchAll() async {
    final data = await _client.from('categories').select().order('name');
    return (data as List<dynamic>)
        .map((m) => Category.fromMap(m as Map<String, dynamic>))
        .toList();
  }

  /// Aggiunge una nuova categoria e la restituisce
  Future<Category> addCategory(Category category) async {
    final data = await _client
        .from('categories')
        .insert(category.toMap())
        .select()
        .single();
    return Category.fromMap(data);
  }
}

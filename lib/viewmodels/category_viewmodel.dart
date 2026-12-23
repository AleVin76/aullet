import 'package:flutter/material.dart';

import '../models/category.dart';
import '../repositories/category_repository.dart';

class CategoryViewModel extends ChangeNotifier {
  final _repo = CategoryRepository();

  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _error;

  /// Carica le categorie dal repository
  Future<void> loadCategories() async {
    _setLoading(true);
    try {
      _categories = await _repo.fetchAll();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  /// Aggiunge una categoria personalizzata. Restituisce la categoria creata
  /// oppure null in caso di errore.
  Future<Category?> addCategory({
    required String name,
    required String icon,
    required String color,
  }) async {
    _error = null;
    try {
      final created = await _repo.addCategory(
        Category(id: '', name: name.trim(), icon: icon, color: color),
      );
      _categories = [..._categories, created]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      notifyListeners();
      return created;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Restituisce la categoria con l'id indicato (o una categoria "Sconosciuta")
  Category byId(String id) => _categories.firstWhere(
    (c) => c.id == id,
    orElse: () => Category(
      id: '',
      name: 'Sconosciuta',
      icon: 'category',
      color: 'FF9E9E9E',
    ),
  );

  void _setLoading(bool v) {
    _isLoading = v;
    if (v) _error = null;
    notifyListeners();
  }
}

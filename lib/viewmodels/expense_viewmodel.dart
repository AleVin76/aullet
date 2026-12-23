import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/expense.dart';
import '../repositories/expense_repository.dart';

class ExpenseViewModel extends ChangeNotifier {
  final _repo = ExpenseRepository();

  List<Expense> _expenses = [];
  bool _isLoading = false;
  String? _errorMessage;

  //* filtri della lista
  String? _categoryFilter; // null = tutte
  bool _newestFirst = true;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get categoryFilter => _categoryFilter;
  bool get newestFirst => _newestFirst;

  /// Lista filtrata per categoria e ordinata per data
  List<Expense> get visibleExpenses {
    final list = _categoryFilter == null
        ? [..._expenses]
        : _expenses.where((e) => e.categoryId == _categoryFilter).toList();
    list.sort(
      (a, b) =>
          _newestFirst ? b.date.compareTo(a.date) : a.date.compareTo(b.date),
    );
    return list;
  }

  double get visibleTotal =>
      visibleExpenses.fold(0.0, (sum, e) => sum + e.amount);

  String _requireUserId() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) throw Exception('Utente non autenticato');
    return user.id;
  }

  String? get currentUserId => Supabase.instance.client.auth.currentUser?.id;

  //* Carica tutte le spese dell'utente
  Future<void> loadExpenses() async {
    _setLoading(true);
    try {
      _expenses = await _repo.fetchExpenses(_requireUserId());
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  //* Inserisce una nuova spesa e ricarica la lista
  Future<bool> addExpense(Expense exp) async {
    _setLoading(true);
    try {
      final userId = _requireUserId();
      await _repo.insertExpense(exp);
      _expenses = await _repo.fetchExpenses(userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  //* Metodo per l'aggiornamento della spesa
  Future<bool> updateExpense(Expense exp) async {
    _setLoading(true);
    try {
      final userId = _requireUserId();
      await _repo.updateExpense(exp);
      _expenses = await _repo.fetchExpenses(userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  //* Metodo per la cancellazione e aggiornamento della lista
  Future<bool> deleteExpense(String id) async {
    _setLoading(true);
    try {
      final userId = _requireUserId();
      await _repo.deleteExpense(id);
      _expenses = await _repo.fetchExpenses(userId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void setCategoryFilter(String? categoryId) {
    _categoryFilter = categoryId;
    notifyListeners();
  }

  void toggleSort() {
    _newestFirst = !_newestFirst;
    notifyListeners();
  }

  /// Svuota lo stato (usato al logout)
  void clear() {
    _expenses = [];
    _categoryFilter = null;
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    if (value) _errorMessage = null;
    notifyListeners();
  }
}

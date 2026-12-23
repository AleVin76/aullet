import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/category.dart';
import '../models/expense.dart';
import '../repositories/category_repository.dart';
import '../repositories/expense_repository.dart';

class StatisticsViewModel extends ChangeNotifier {
  final _repo = ExpenseRepository();
  //* per recuperare le categorie dal db
  final _catRepo = CategoryRepository();

  List<Expense> _allExpenses = [];
  List<Category> _allCategories = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _monthFilter;

  //* getter
  List<Expense> get allExpenses => _allExpenses;
  List<Category> get allCategories => _allCategories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get monthFilter => _monthFilter;

  /// Anni presenti nelle spese (più l'anno corrente), ordinati
  List<int> get availableYears {
    final years = _allExpenses.map((e) => e.date.year).toSet()
      ..add(DateTime.now().year);
    return years.toList()..sort();
  }

  /// Carica tutte le spese dell'utente e le categorie
  Future<void> loadExpenses() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('Utente non autenticato');
      final results = await Future.wait([
        _repo.fetchExpenses(user.id),
        _catRepo.fetchAll(),
      ]);
      _allExpenses = results[0] as List<Expense>;
      _allCategories = results[1] as List<Category>;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void setMonthFilter(int? month) {
    _monthFilter = month;
    notifyListeners();
  }

  //* Calcola totale spese per mese per l'anno selezionato
  Map<int, double> calculateMonthlyExpenses(int year) {
    final Map<int, double> totals = {for (var m = 1; m <= 12; m++) m: 0.0};
    for (final exp in _allExpenses) {
      if (exp.date.year == year &&
          (_monthFilter == null || exp.date.month == _monthFilter)) {
        totals[exp.date.month] = totals[exp.date.month]! + exp.amount;
      }
    }
    return totals;
  }

  //* Totale spese per categoria (anno + eventuale filtro mese)
  Map<Category, double> calculateExpensesByCategory(int year) {
    final Map<String, double> temp = {};
    for (final exp in _allExpenses) {
      if (exp.date.year == year &&
          (_monthFilter == null || exp.date.month == _monthFilter)) {
        temp.update(
          exp.categoryId,
          (v) => v + exp.amount,
          ifAbsent: () => exp.amount,
        );
      }
    }
    // Mappa categoryId -> Category
    final result = <Category, double>{};
    for (final cat in _allCategories) {
      final val = temp[cat.id] ?? 0.0;
      if (val > 0) result[cat] = val;
    }
    return result;
  }

  //* Calcola il totale delle spese per anno/mese specifici
  //* Restituisce 0.0 se non ci sono spese nel periodo
  Future<double> calculateTotalForPeriod(int year, int? month) async {
    double total = 0.0;
    for (final exp in _allExpenses) {
      if (exp.date.year == year && (month == null || exp.date.month == month)) {
        total += exp.amount;
      }
    }
    return total;
  }

  //* Confronta due periodi (anno1, mese1) vs (anno2, mese2)
  //* Ritorna mappa con chiavi 'period1', 'period2', 'difference', 'percentChange'
  Future<Map<String, dynamic>> comparePeriods(
    int year1,
    int? month1,
    int year2,
    int? month2,
  ) async {
    final total1 = await calculateTotalForPeriod(year1, month1);
    final total2 = await calculateTotalForPeriod(year2, month2);
    final diff = total1 - total2;
    final percent = total2 != 0 ? (diff / total2) * 100 : 0.0;
    return {
      'period1': total1,
      'period2': total2,
      'difference': diff,
      'percentChange': percent,
    };
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

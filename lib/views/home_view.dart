import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../utils/color_utils.dart';
import '../utils/formatters.dart';
import '../utils/icon_map.dart';
import '../viewmodels/category_viewmodel.dart';
import '../viewmodels/expense_viewmodel.dart';
import 'expenses/new_expense_page.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    await Future.wait([
      context.read<ExpenseViewModel>().loadExpenses(),
      context.read<CategoryViewModel>().loadCategories(),
    ]);
  }

  Future<void> _openForm([Expense? expense]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NewExpensePage(expense: expense)),
    );
    if (!mounted) return;
    // Ricarica lista dopo il ritorno dalla form
    context.read<ExpenseViewModel>().loadExpenses();
  }

  Future<void> _confirmDelete(Expense exp) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Elimina spesa'),
        content: Text(
          'Vuoi eliminare la spesa di ${formatCurrency(exp.amount)} del ${formatDate(exp.date)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annulla'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final vm = context.read<ExpenseViewModel>();
      final done = await vm.deleteExpense(exp.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            done ? 'Spesa eliminata' : (vm.errorMessage ?? 'Errore'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenseVM = context.watch<ExpenseViewModel>();
    final catVM = context.watch<CategoryViewModel>();
    final loading =
        (expenseVM.isLoading && expenseVM.expenses.isEmpty) ||
        (catVM.isLoading && catVM.categories.isEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Spese')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _reload,
              child: _buildBody(expenseVM, catVM),
            ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              tooltip: 'Home',
              icon: const Icon(Icons.home),
              onPressed: () {},
            ),
            //* bottone per la vista delle statistiche
            IconButton(
              tooltip: 'Statistiche',
              icon: const Icon(Icons.bar_chart),
              onPressed: () => Navigator.pushNamed(context, '/statistics'),
            ),
            const SizedBox(width: 48), // spazio per il FAB
            IconButton(
              tooltip: 'Profilo',
              icon: const Icon(Icons.person),
              onPressed: () => Navigator.pushNamed(context, '/profile'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Aggiungi spesa',
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildBody(ExpenseViewModel expenseVM, CategoryViewModel catVM) {
    if (expenseVM.errorMessage != null && expenseVM.expenses.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 12),
          Text(expenseVM.errorMessage!, textAlign: TextAlign.center),
        ],
      );
    }

    if (expenseVM.expenses.isEmpty) {
      return ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.3),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Non ci sono spese inserite',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Aggiungi Spesa'),
                  onPressed: () => _openForm(),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final expenses = expenseVM.visibleExpenses;

    return Column(
      children: [
        // filtro categoria + ordinamento
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: DropdownButton<String?>(
                  isExpanded: true,
                  value: expenseVM.categoryFilter,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tutte')),
                    ...catVM.categories.map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ),
                  ],
                  onChanged: expenseVM.setCategoryFilter,
                ),
              ),
              const Icon(Icons.filter_alt),
              IconButton(
                tooltip: expenseVM.newestFirst
                    ? 'Più recenti prima'
                    : 'Meno recenti prima',
                icon: Icon(
                  expenseVM.newestFirst
                      ? Icons.arrow_downward
                      : Icons.arrow_upward,
                ),
                onPressed: expenseVM.toggleSort,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${expenses.length} spese'),
              Text(
                'Totale: ${formatCurrency(expenseVM.visibleTotal)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: expenses.isEmpty
              ? ListView(
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(
                        child: Text('Nessuna spesa per questa categoria'),
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: expenses.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final exp = expenses[index];
                    final cat = catVM.byId(exp.categoryId);
                    final color = parseHexColor(cat.color);
                    final hasDesc =
                        exp.description != null && exp.description!.isNotEmpty;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withValues(alpha: 0.15),
                        child: Icon(iconFor(cat.icon), color: color),
                      ),
                      title: Text(
                        formatCurrency(exp.amount),
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${cat.name} · ${formatDate(exp.date)}'
                        '${hasDesc ? '\n${exp.description}' : ''}',
                      ),
                      isThreeLine: hasDesc,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Modifica',
                            icon: const Icon(Icons.edit),
                            onPressed: () => _openForm(exp),
                          ),
                          IconButton(
                            tooltip: 'Elimina',
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(exp),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

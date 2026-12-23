import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/expense.dart';
import '../../utils/color_utils.dart';
import '../../utils/formatters.dart';
import '../../utils/icon_map.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/expense_viewmodel.dart';

/// Pagina per inserire una nuova spesa o modificarne una esistente
/// (se viene passata [expense]).
class NewExpensePage extends StatefulWidget {
  final Expense? expense;
  const NewExpensePage({super.key, this.expense});

  @override
  State<NewExpensePage> createState() => _NewExpensePageState();
}

class _NewExpensePageState extends State<NewExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _categoryId;
  DateTime _date = DateTime.now();

  bool get _isEdit => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    if (e != null) {
      _amountCtrl.text = e.amount.toStringAsFixed(2);
      _descCtrl.text = e.description ?? '';
      _categoryId = e.categoryId;
      _date = e.date;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final catVM = context.read<CategoryViewModel>();
      if (catVM.categories.isEmpty) catVM.loadCategories();
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('it', 'IT'),
    );
    if (picked != null) setState(() => _date = picked);
  }

  double? _parseAmount(String? v) =>
      double.tryParse((v ?? '').trim().replaceAll(',', '.'));

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<ExpenseViewModel>();
    final userId = vm.currentUserId;
    if (userId == null) return;

    final desc = _descCtrl.text.trim();
    final exp = Expense(
      id: widget.expense?.id ?? '',
      userId: userId,
      categoryId: _categoryId!,
      amount: _parseAmount(_amountCtrl.text)!,
      date: _date,
      description: desc.isEmpty ? null : desc,
    );

    final ok = _isEdit ? await vm.updateExpense(exp) : await vm.addExpense(exp);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Errore nel salvataggio')),
      );
    }
  }

  Future<void> _addCategoryDialog() async {
    final nameCtrl = TextEditingController();
    String icon = 'category';
    Color color = Colors.teal;
    const palette = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.indigo,
      Colors.blue,
      Colors.teal,
      Colors.green,
      Colors.lime,
      Colors.amber,
      Colors.orange,
      Colors.brown,
      Colors.blueGrey,
    ];

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Nuova categoria'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nome'),
                ),
                const SizedBox(height: 12),
                const Text('Icona'),
                Wrap(
                  spacing: 4,
                  children: iconMap.entries
                      .map(
                        (e) => IconButton(
                          isSelected: icon == e.key,
                          color: icon == e.key ? color : null,
                          icon: Icon(e.value),
                          onPressed: () => setLocal(() => icon = e.key),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                const Text('Colore'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: palette
                      .map(
                        (c) => GestureDetector(
                          onTap: () => setLocal(() => color = c),
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: c,
                            child: color == c
                                ? const Icon(
                                    Icons.check,
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annulla'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('Aggiungi'),
            ),
          ],
        ),
      ),
    );

    if (created == true && mounted) {
      final catVM = context.read<CategoryViewModel>();
      final cat = await catVM.addCategory(
        name: nameCtrl.text,
        icon: icon,
        color: colorToHex(color),
      );
      if (!mounted) return;
      if (cat != null) {
        setState(() => _categoryId = cat.id);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(catVM.errorMessage ?? 'Errore')));
      }
    }
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catVM = context.watch<CategoryViewModel>();
    final expenseVM = context.watch<ExpenseViewModel>();
    final categories = catVM.categories;
    final validCategory = categories.any((c) => c.id == _categoryId)
        ? _categoryId
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Modifica Spesa' : 'Nuova Spesa')),
      body: catVM.isLoading && categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            key: ValueKey(validCategory),
                            initialValue: validCategory,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Categoria',
                            ),
                            items: categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Row(
                                      children: [
                                        Icon(
                                          iconFor(c.icon),
                                          color: parseHexColor(c.color),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            c.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _categoryId = v),
                            validator: (v) =>
                                v == null ? 'Seleziona una categoria' : null,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Nuova categoria',
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: _addCategoryDialog,
                        ),
                      ],
                    ),
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Importo',
                        prefixText: '€ ',
                      ),
                      validator: (v) {
                        final a = _parseAmount(v);
                        if (a == null) return 'Inserisci un importo valido';
                        if (a <= 0) return 'L\'importo deve essere positivo';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: Text('Data: ${formatDate(_date)}')),
                        TextButton.icon(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: _pickDate,
                          label: const Text('Seleziona'),
                        ),
                      ],
                    ),
                    TextFormField(
                      controller: _descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Descrizione (opzionale)',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),
                    expenseVM.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: _save,
                            child: Text(
                              _isEdit ? 'Aggiorna Spesa' : 'Salva Spesa',
                            ),
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}

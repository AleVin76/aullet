import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../utils/color_utils.dart';
import '../../utils/formatters.dart';
import '../../viewmodels/statistics_viewmodel.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});
  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  int _selectedYear = DateTime.now().year;

  //* parametri per il confronto fra periodi
  int _year1 = DateTime.now().year;
  int? _month1;
  int _year2 = DateTime.now().year - 1;
  int? _month2;
  Map<String, dynamic>? _comparison;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StatisticsViewModel>().loadExpenses();
    });
  }

  Future<void> _doCompare() async {
    final vm = context.read<StatisticsViewModel>();
    final result = await vm.comparePeriods(_year1, _month1, _year2, _month2);
    setState(() => _comparison = result);
  }

  /// Massimo dell'asse Y arrotondato, con un minimo per evitare grafici piatti
  double _computeMaxY(Map<int, double> totals) {
    final maxVal = totals.values.fold<double>(0, math.max);
    return maxVal <= 0 ? 10 : maxVal * 1.2;
  }

  List<int> _yearsWith(List<int> years, int extra) {
    final s = {...years, extra}.toList()..sort();
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StatisticsViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiche')),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : vm.errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  vm.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: vm.loadExpenses,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildFilters(vm),
                    const SizedBox(height: 16),
                    _buildMonthlySection(vm),
                    const SizedBox(height: 32),
                    _buildCategorySection(vm),
                    const SizedBox(height: 32),
                    _buildComparisonSection(vm),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  // ---------------------------------------------------------------- filtri
  Widget _buildFilters(StatisticsViewModel vm) {
    final years = _yearsWith(vm.availableYears, _selectedYear);
    return Row(
      children: [
        // Dropdown anno
        Expanded(
          child: DropdownButton<int>(
            isExpanded: true,
            value: _selectedYear,
            items: years
                .map(
                  (y) => DropdownMenuItem(value: y, child: Text(y.toString())),
                )
                .toList(),
            onChanged: (y) {
              if (y != null) setState(() => _selectedYear = y);
            },
          ),
        ),
        const SizedBox(width: 12),
        // Dropdown mese
        Expanded(
          child: DropdownButton<int?>(
            isExpanded: true,
            value: vm.monthFilter,
            items: [
              const DropdownMenuItem(value: null, child: Text('Tutti i mesi')),
              ...List.generate(12, (i) => i + 1).map(
                (m) => DropdownMenuItem(value: m, child: Text(monthName(m))),
              ),
            ],
            onChanged: vm.setMonthFilter,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------- grafico mensile
  Widget _buildMonthlySection(StatisticsViewModel vm) {
    final totals = vm.calculateMonthlyExpenses(_selectedYear);
    final yearTotal = totals.values.fold<double>(0, (a, b) => a + b);
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          vm.monthFilter == null
              ? 'Totale anno $_selectedYear: ${formatCurrency(yearTotal)}'
              : 'Totale ${monthName(vm.monthFilter!)} $_selectedYear: ${formatCurrency(yearTotal)}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 260,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: _computeMaxY(totals),
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                    '${monthShortName(group.x)}\n${formatCurrency(rod.toY)}',
                    const TextStyle(color: Colors.white),
                  ),
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    getTitlesWidget: (v, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        v.toStringAsFixed(0),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (v, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        monthShortName(v.toInt()),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
              ),
              barGroups: totals.entries
                  .map(
                    (e) => BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: e.value,
                          width: 14,
                          color: primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------ grafico categorie
  Widget _buildCategorySection(StatisticsViewModel vm) {
    final byCat = vm.calculateExpensesByCategory(_selectedYear);
    final total = byCat.values.fold<double>(0, (a, b) => a + b);
    final entries = byCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Distribuzione per Categoria',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        if (entries.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('Nessuna spesa nel periodo selezionato')),
          )
        else ...[
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 36,
                sections: entries
                    .map(
                      (e) => PieChartSectionData(
                        value: e.value,
                        color: parseHexColor(e.key.color),
                        radius: 70,
                        title: total > 0 && e.value / total >= 0.06
                            ? '${(e.value / total * 100).toStringAsFixed(0)}%'
                            : '',
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: entries.map((e) => _legendItem(e.key, e.value)).toList(),
          ),
        ],
      ],
    );
  }

  Widget _legendItem(Category cat, double value) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      CircleAvatar(radius: 6, backgroundColor: parseHexColor(cat.color)),
      const SizedBox(width: 4),
      Text('${cat.name} (${formatCurrency(value)})'),
    ],
  );

  // --------------------------------------------------- confronto periodi
  Widget _buildYearDropdown(StatisticsViewModel vm, {required bool isFirst}) {
    final value = isFirst ? _year1 : _year2;
    final years = _yearsWith(vm.availableYears, value);
    return DropdownButton<int>(
      isExpanded: true,
      value: value,
      items: years
          .map((y) => DropdownMenuItem(value: y, child: Text(y.toString())))
          .toList(),
      onChanged: (y) {
        if (y != null) setState(() => isFirst ? _year1 = y : _year2 = y);
      },
    );
  }

  Widget _buildMonthDropdown({required bool isFirst}) {
    final value = isFirst ? _month1 : _month2;
    return DropdownButton<int?>(
      isExpanded: true,
      value: value,
      items: [
        const DropdownMenuItem(value: null, child: Text('Tutti i mesi')),
        ...List.generate(
          12,
          (i) => i + 1,
        ).map((m) => DropdownMenuItem(value: m, child: Text(monthName(m)))),
      ],
      onChanged: (m) {
        setState(() {
          if (isFirst) {
            _month1 = m;
          } else {
            _month2 = m;
          }
        });
      },
    );
  }

  String _periodLabel(int year, int? month) =>
      month == null ? '$year' : '${monthShortName(month)} $year';

  Widget _buildComparisonSection(StatisticsViewModel vm) {
    final c = _comparison;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Confronto fra periodi',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        // Selezione Periodo 1
        Row(
          children: [
            const SizedBox(width: 28, child: Text('P1')),
            Expanded(child: _buildYearDropdown(vm, isFirst: true)),
            const SizedBox(width: 8),
            Expanded(child: _buildMonthDropdown(isFirst: true)),
          ],
        ),
        const SizedBox(height: 8),
        // Selezione Periodo 2
        Row(
          children: [
            const SizedBox(width: 28, child: Text('P2')),
            Expanded(child: _buildYearDropdown(vm, isFirst: false)),
            const SizedBox(width: 8),
            Expanded(child: _buildMonthDropdown(isFirst: false)),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.compare_arrows),
            onPressed: _doCompare,
            label: const Text('Confronta'),
          ),
        ),
        if (c != null) ...[
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    'Totale ${_periodLabel(_year1, _month1)}: ${formatCurrency(c['period1'] as double)}',
                  ),
                  Text(
                    'Totale ${_periodLabel(_year2, _month2)}: ${formatCurrency(c['period2'] as double)}',
                  ),
                  Text(
                    'Differenza: ${formatCurrency(c['difference'] as double)}',
                  ),
                  Text(
                    'Variazione %: ${(c['percentChange'] as double).toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: (c['difference'] as double) > 0
                          ? Colors.red
                          : Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Grafico a colonne comparativo
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: true),
                borderData: FlBorderData(show: false),
                alignment: BarChartAlignment.spaceAround,
                maxY:
                    math.max(c['period1'] as double, c['period2'] as double) > 0
                    ? math.max(c['period1'] as double, c['period2'] as double) *
                          1.2
                    : 10,
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (x, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          x.toInt() == 0
                              ? _periodLabel(_year1, _month1)
                              : _periodLabel(_year2, _month2),
                        ),
                      ),
                    ),
                  ),
                ),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: c['period1'] as double,
                        width: 28,
                        color: Colors.indigo,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: c['period2'] as double,
                        width: 28,
                        color: Colors.teal,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

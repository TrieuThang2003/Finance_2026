import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../transactions/transaction_controller.dart';
import '../../../shared/widgets/premium_page.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transactionsProvider);
    final remaining = state.balance;
    final expenseByCategory = <String, double>{};
    for (final expense in state.expenses) {
      expenseByCategory.update(expense.category, (v) => v + expense.amount, ifAbsent: () => expense.amount);
    }

    return PremiumPage(
      child: RefreshIndicator(
        onRefresh: ref.read(transactionsProvider.notifier).refreshData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
          Text('Tổng quan tài chính', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          // Tổng hợp stats
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _StatCard(
                label: 'Thu nhập',
                value: state.totalIncome,
                icon: Icons.trending_up,
                color: Colors.green,
              ),
              _StatCard(
                label: 'Chi tiêu',
                value: state.totalExpense,
                icon: Icons.trending_down,
                color: Colors.red,
              ),
              _StatCard(
                label: 'Số dư',
                value: remaining,
                icon: Icons.wallet,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Phân bổ chi tiêu
          if (expenseByCategory.isNotEmpty) ...[
            Text('Phân bổ chi tiêu theo danh mục', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surface,
              ),
              child: SizedBox(
                height: 240,
                child: PieChart(
                  PieChartData(
                    sections: expenseByCategory.entries
                        .map(
                          (entry) => PieChartSectionData(
                            value: entry.value,
                            title: '${entry.key}\n${(entry.value / state.totalExpense * 100).toStringAsFixed(1)}%',
                            radius: 80,
                            titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
          // Biểu đồ cột
          Text('Xu hướng thu/chi', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).colorScheme.surface,
            ),
            child: SizedBox(
              height: 240,
              child: BarChart(
                BarChartData(
                  barGroups: List.generate(7, (index) {
                    final income = index < state.incomes.length ? state.incomes[index].amount / 100000 : 0.0;
                    final expense = index < state.expenses.length ? state.expenses[index].amount / 100000 : 0.0;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(toY: income, color: Colors.green, width: 8),
                        BarChartRodData(toY: expense, color: Colors.red, width: 8),
                      ],
                    );
                  }),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
                          return Text(days[value.toInt() % 7]);
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Ghi chú
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(width: 8),
                  const Text('Thu nhập', style: TextStyle(fontSize: 12)),
                  const SizedBox(width: 16),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(width: 8),
                  const Text('Chi tiêu', style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final double value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodyMedium),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                '${value.toStringAsFixed(0)}đ',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

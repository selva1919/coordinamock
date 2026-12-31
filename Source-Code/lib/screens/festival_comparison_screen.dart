import 'package:material_ui/material_ui.dart';

import '../models/festival_models.dart';
import '../providers/festival_controller.dart';
import '../widgets/widgets.dart';

class FestivalComparisonScreen extends StatefulWidget {
  const FestivalComparisonScreen({super.key, required this.controller});

  final FestivalController controller;

  @override
  State<FestivalComparisonScreen> createState() =>
      _FestivalComparisonScreenState();
}

class _FestivalComparisonScreenState extends State<FestivalComparisonScreen> {
  String? _planAId;
  String? _planBId;

  double _parseBudget(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0;
  }

  double _planReadiness(FestivalPlan plan) {
    if (plan.isActive) return widget.controller.overallReadiness;
    final budgetScore = _parseBudget(plan.budgetEstimate) > 0 ? 0.35 : 0.15;
    final descScore = plan.description.isNotEmpty ? 0.25 : 0.10;
    final dateScore = plan.dateRange.isNotEmpty ? 0.20 : 0.05;
    return (budgetScore + descScore + dateScore).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final plans = widget.controller.plans;

    if (plans.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('Compare festivals')),
        body: const EmptyState(
          icon: Icons.compare_arrows,
          title: 'Add at least 2 festival plans',
          subtitle: 'Create another plan to compare budgets and readiness.',
        ),
      );
    }

    final planA = plans.firstWhere(
      (p) => p.id == _planAId,
      orElse: () => plans[0],
    );
    final planB = plans.firstWhere(
      (p) => p.id == _planBId,
      orElse: () => plans[1],
    );

    final budgetA = _parseBudget(planA.budgetEstimate);
    final budgetB = _parseBudget(planB.budgetEstimate);
    final peopleA = planA.expectedGuests;
    final peopleB = planB.expectedGuests;
    final needsCostA =
        planA.isActive ? widget.controller.totalNeedsCost : budgetA * 0.45;
    final needsCostB =
        planB.isActive ? widget.controller.totalNeedsCost : budgetB * 0.45;
    final readyA = (_planReadiness(planA) * 100).round();
    final readyB = (_planReadiness(planB) * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Compare festivals')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Select plans to compare', style: textTheme.titleMedium),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: planA.id,
                    decoration: const InputDecoration(labelText: 'Plan A'),
                    items: plans
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(
                              p.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _planAId = value),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: planB.id,
                    decoration: const InputDecoration(labelText: 'Plan B'),
                    items: plans
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(
                              p.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _planBId = value),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _ComparisonMetricCard(
            title: 'Budget',
            icon: Icons.account_balance_wallet_outlined,
            labelA: planA.name,
            valueTextA: '\$${budgetA.toStringAsFixed(0)}',
            valueA: budgetA,
            labelB: planB.name,
            valueTextB: '\$${budgetB.toStringAsFixed(0)}',
            valueB: budgetB,
            colorA: colors.primary,
            colorB: colors.tertiary,
          ),
          const SizedBox(height: 12),
          _ComparisonMetricCard(
            title: 'People (expected guests)',
            icon: Icons.groups_outlined,
            labelA: planA.name,
            valueTextA: '$peopleA guests',
            valueA: peopleA.toDouble(),
            labelB: planB.name,
            valueTextB: '$peopleB guests',
            valueB: peopleB.toDouble(),
            colorA: colors.primary,
            colorB: colors.tertiary,
          ),
          const SizedBox(height: 12),
          _ComparisonMetricCard(
            title: 'Estimated needs cost',
            icon: Icons.inventory_2_outlined,
            labelA: planA.name,
            valueTextA: '\$${needsCostA.toStringAsFixed(0)}',
            valueA: needsCostA,
            labelB: planB.name,
            valueTextB: '\$${needsCostB.toStringAsFixed(0)}',
            valueB: needsCostB,
            colorA: colors.primary,
            colorB: colors.tertiary,
          ),
          const SizedBox(height: 12),
          _ComparisonMetricCard(
            title: 'Readiness score',
            icon: Icons.insights_outlined,
            labelA: planA.name,
            valueTextA: '$readyA%',
            valueA: readyA.toDouble(),
            labelB: planB.name,
            valueTextB: '$readyB%',
            valueB: readyB.toDouble(),
            maxOverride: 100,
            colorA: colors.primary,
            colorB: colors.tertiary,
          ),
        ],
      ),
    );
  }
}

class _ComparisonMetricCard extends StatelessWidget {
  const _ComparisonMetricCard({
    required this.title,
    required this.icon,
    required this.labelA,
    required this.valueTextA,
    required this.valueA,
    required this.labelB,
    required this.valueTextB,
    required this.valueB,
    required this.colorA,
    required this.colorB,
    this.maxOverride,
  });

  final String title;
  final IconData icon;
  final String labelA;
  final String valueTextA;
  final double valueA;
  final String labelB;
  final String valueTextB;
  final double valueB;
  final Color colorA;
  final Color colorB;
  final double? maxOverride;

  @override
  Widget build(BuildContext context) {
    final maxValue = maxOverride ??
        (valueA > valueB ? valueA : valueB).clamp(1.0, double.infinity);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: colorA),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _BarRow(
              label: labelA,
              valueText: valueTextA,
              progress: (valueA / maxValue).clamp(0.0, 1.0),
              color: colorA,
            ),
            const SizedBox(height: 10),
            _BarRow(
              label: labelB,
              valueText: valueTextB,
              progress: (valueB / maxValue).clamp(0.0, 1.0),
              color: colorB,
            ),
          ],
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.label,
    required this.valueText,
    required this.progress,
    required this.color,
  });

  final String label;
  final String valueText;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valueText,
              style: TextStyle(fontWeight: FontWeight.w800, color: color),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            color: color,
          ),
        ),
      ],
    );
  }
}

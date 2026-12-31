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

  String _deltaBadge(double a, double b, String prefix, String suffix) {
    final diff = (a - b).abs();
    if (diff < 0.01) return 'Equal';
    return '$prefix${diff.toStringAsFixed(0)}$suffix diff';
  }

  String _leaderName(double a, double b, String nameA, String nameB) {
    if ((a - b).abs() < 0.01) return 'Tied';
    return a > b ? nameA : nameB;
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

    final highlights = <String>[
      if (budgetA != budgetB)
        '${_leaderName(budgetA, budgetB, planA.name, planB.name)} has a \$${(budgetA - budgetB).abs().toStringAsFixed(0)} larger budget.',
      if (peopleA != peopleB)
        '${_leaderName(peopleA.toDouble(), peopleB.toDouble(), planA.name, planB.name)} expects ${(peopleA - peopleB).abs()} more guests.',
      if (readyA != readyB)
        '${_leaderName(readyA.toDouble(), readyB.toDouble(), planA.name, planB.name)} leads in readiness by ${(readyA - readyB).abs()}%.',
      if (budgetA == budgetB && peopleA == peopleB && readyA == readyB)
        'Both plans are closely matched across budget, guests, and readiness.',
    ];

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
          const SizedBox(height: 14),
          Card(
            margin: EdgeInsets.zero,
            color: colors.primaryContainer.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Key differences',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...highlights.map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.arrow_right,
                            size: 18,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(child: Text(line)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _ComparisonMetricCard(
            title: 'Budget',
            icon: Icons.account_balance_wallet_outlined,
            diffBadge: _deltaBadge(budgetA, budgetB, '\$', ''),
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
            diffBadge: _deltaBadge(
              peopleA.toDouble(),
              peopleB.toDouble(),
              '',
              ' guests',
            ),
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
            diffBadge: _deltaBadge(needsCostA, needsCostB, '\$', ''),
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
            diffBadge: _deltaBadge(
              readyA.toDouble(),
              readyB.toDouble(),
              '',
              '%',
            ),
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
    required this.diffBadge,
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
  final String diffBadge;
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
    final aLeads = valueA > valueB;
    final bLeads = valueB > valueA;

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
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: (aLeads ? colorA : colorB).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    diffBadge,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: aLeads ? colorA : colorB,
                    ),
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
              isLeader: aLeads,
            ),
            const SizedBox(height: 10),
            _BarRow(
              label: labelB,
              valueText: valueTextB,
              progress: (valueB / maxValue).clamp(0.0, 1.0),
              color: colorB,
              isLeader: bLeads,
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
    required this.isLeader,
  });

  final String label;
  final String valueText;
  final double progress;
  final Color color;
  final bool isLeader;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (isLeader) ...[
              Icon(Icons.star_rounded, size: 16, color: color),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: isLeader ? FontWeight.w800 : FontWeight.w600,
                ),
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

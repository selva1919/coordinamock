import 'package:material_ui/material_ui.dart';

import '../providers/festival_controller.dart';
import '../widgets/widgets.dart';

class ReadinessDashboardScreen extends StatelessWidget {
  const ReadinessDashboardScreen({
    super.key,
    required this.controller,
  });

  final FestivalController controller;

  String _readinessLabel(double score) {
    if (score >= 0.8) return 'Festival ready';
    if (score >= 0.5) return 'On track';
    return 'Needs attention';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final readiness = controller.overallReadiness;
    final readinessPercent = (readiness * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Readiness dashboard')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 104,
                        height: 104,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: readiness,
                              strokeWidth: 10,
                              strokeCap: StrokeCap.round,
                              backgroundColor: colors.surfaceContainerHighest,
                              color: readiness >= 0.75
                                  ? colors.primary
                                  : colors.tertiary,
                            ),
                            Center(
                              child: Text(
                                '$readinessPercent%',
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Overall festival readiness',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                _readinessLabel(readiness),
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Weighted across tasks (60%), volunteers (25%), and active plans (15%).',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
                children: [
                  StatCard(
                    label: 'Total plans',
                    value: '${controller.events.length}',
                    icon: Icons.event_note_outlined,
                    color: colors.primary,
                    subtitle: '${controller.totalRsvps} RSVPs',
                  ),
                  StatCard(
                    label: 'Completed needs',
                    value: '${controller.completedTaskCount}',
                    icon: Icons.check_circle_outline,
                    color: colors.primary,
                    subtitle: 'Done',
                  ),
                  StatCard(
                    label: 'Pending tasks',
                    value: '${controller.pendingTaskCount}',
                    icon: Icons.pending_actions_outlined,
                    color: colors.tertiary,
                    subtitle: 'Open',
                  ),
                  StatCard(
                    label: 'Volunteers ready',
                    value:
                        '${controller.checkedInVolunteerCount}/${controller.volunteers.length}',
                    icon: Icons.groups_outlined,
                    color: colors.secondary,
                    subtitle: 'Checked in',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Category breakdown'),
              const SizedBox(height: 8),
              _BreakdownBar(
                label: 'Tasks completed',
                value: controller.taskProgress,
                detail:
                    '${controller.completedTaskCount} of ${controller.tasks.length}',
                color: colors.primary,
              ),
              const SizedBox(height: 10),
              _BreakdownBar(
                label: 'Volunteers checked in',
                value: controller.volunteerCheckInRate,
                detail:
                    '${controller.checkedInVolunteerCount} of ${controller.volunteers.length}',
                color: colors.tertiary,
              ),
              const SizedBox(height: 10),
              _BreakdownBar(
                label: 'Pinned notices',
                value: controller.announcements.isEmpty
                    ? 0
                    : controller.announcements
                            .where((a) => a.isPinned)
                            .length /
                        controller.announcements.length,
                detail:
                    '${controller.announcements.where((a) => a.isPinned).length} of ${controller.announcements.length}',
                color: colors.secondary,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BreakdownBar extends StatelessWidget {
  const _BreakdownBar({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });

  final String label;
  final double value;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(detail),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

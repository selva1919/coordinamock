import 'package:material_ui/material_ui.dart';

import '../providers/festival_controller.dart';
import '../widgets/widgets.dart';
import 'festival_plans_screen.dart';
import 'global_search_screen.dart';
import 'journal_screen.dart';
import 'needs_management_screen.dart';
import 'readiness_dashboard_screen.dart';

class HomeOverviewScreen extends StatelessWidget {
  const HomeOverviewScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
  });

  final FestivalController controller;
  final ValueChanged<int> onNavigateTab;

  IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode_outlined;
      case ThemeMode.dark:
        return Icons.dark_mode_outlined;
      case ThemeMode.system:
        return Icons.brightness_auto_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final upcomingEvents = controller.events.take(2).toList();
    final openTasks =
        controller.tasks.where((t) => !t.isCompleted).take(3).toList();
    final pinned =
        controller.announcements.where((a) => a.isPinned).take(1).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Coordina',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Neighbourhood festival hub',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Search all records',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GlobalSearchScreen(
                          controller: controller,
                          onOpenTeamTab: () => onNavigateTab(3),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.search),
                ),
                const SizedBox(width: 8),
                if (controller.isSignedIn) ...[
                  IconButton.filledTonal(
                    tooltip: 'Sign out (${controller.userEmail})',
                    onPressed: controller.signOut,
                    icon: const Icon(Icons.logout),
                  ),
                  const SizedBox(width: 8),
                ],
                IconButton.filledTonal(
                  tooltip: 'Switch theme (${controller.themeMode.name})',
                  onPressed: controller.cycleThemeMode,
                  icon: Icon(_themeIcon(controller.themeMode)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.primary, colors.tertiary],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -28,
                    top: -28,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -20,
                    bottom: -36,
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'UPCOMING FESTIVAL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          controller.festivalName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          controller.festivalDates,
                          style: const TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: controller.taskProgress,
                                  minHeight: 8,
                                  backgroundColor: Colors.white24,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${(controller.overallReadiness * 100).round()}% ready',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ReadinessDashboardScreen(
                                      controller: controller,
                                    ),
                                  ),
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: colors.primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.insights_outlined,
                                size: 18,
                              ),
                              label: const Text('Readiness dashboard'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => FestivalPlansScreen(
                                      controller: controller,
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white70),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.layers_outlined,
                                size: 18,
                              ),
                              label: const Text('Festival plans'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => NeedsManagementScreen(
                                      controller: controller,
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white70),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.inventory_2_outlined,
                                size: 18,
                              ),
                              label: const Text('Needs'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => JournalScreen(
                                      controller: controller,
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white70),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.menu_book_outlined,
                                size: 18,
                              ),
                              label: const Text('Journal'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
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
                  icon: Icons.event_outlined,
                  color: colors.primary,
                  subtitle: '${controller.totalRsvps} RSVPs',
                ),
                StatCard(
                  label: 'Completed needs',
                  value: '${controller.completedTaskCount}',
                  icon: Icons.task_alt,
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
                  label: 'Festival readiness',
                  value: '${(controller.overallReadiness * 100).round()}%',
                  icon: Icons.insights_outlined,
                  color: colors.secondary,
                  subtitle: '${controller.checkedInVolunteerCount} in',
                ),
              ],
            ),
            const SizedBox(height: 18),
            SectionHeader(title: 'Quick actions'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.event_outlined,
                    label: 'Schedule',
                    color: colors.primary,
                    onTap: () => onNavigateTab(1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.checklist_outlined,
                    label: 'Tasks',
                    color: colors.tertiary,
                    onTap: () => onNavigateTab(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.groups_outlined,
                    label: 'Team',
                    color: colors.secondary,
                    onTap: () => onNavigateTab(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickActionTile(
                    icon: Icons.campaign_outlined,
                    label: 'Updates',
                    color: colors.error,
                    onTap: () => onNavigateTab(4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Venue map & navigation'),
            const SizedBox(height: 8),
            const FestivalMapCard(),
            if (pinned.isNotEmpty) ...[
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Pinned notice',
                actionLabel: 'All updates',
                onAction: () => onNavigateTab(4),
              ),
              const SizedBox(height: 6),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: Icon(Icons.push_pin, color: colors.tertiary),
                  title: Text(
                    pinned.first.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    pinned.first.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => onNavigateTab(4),
                ),
              ),
            ],
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Next on schedule',
              actionLabel: 'View all',
              onAction: () => onNavigateTab(1),
            ),
            const SizedBox(height: 6),
            ...upcomingEvents.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: const Icon(Icons.celebration_outlined),
                    ),
                    title: Text(
                      event.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('${event.dateLabel} • ${event.venue}'),
                    trailing: Text(
                      '${event.rsvpCount}',
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                    onTap: () => onNavigateTab(1),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SectionHeader(
              title: 'Open tasks',
              actionLabel: 'Manage',
              onAction: () => onNavigateTab(2),
            ),
            const SizedBox(height: 6),
            if (openTasks.isEmpty)
              const Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('All festival tasks are completed!'),
                ),
              )
            else
              ...openTasks.map(
                (task) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: CheckboxListTile(
                      value: task.isCompleted,
                      onChanged: (_) => controller.toggleTask(task.id),
                      title: Text(task.title),
                      subtitle: Text('${task.assignee} • Due ${task.dueLabel}'),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.11),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

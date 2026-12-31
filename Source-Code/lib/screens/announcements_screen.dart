import 'package:material_ui/material_ui.dart';

import '../providers/festival_controller.dart';
import '../widgets/widgets.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key, required this.controller});

  final FestivalController controller;

  void _openPostSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final messageCtrl = TextEditingController();
    final authorCtrl = TextEditingController(text: 'Committee');
    var pin = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.viewInsetsOf(context).bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Post neighbourhood update',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Headline'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: messageCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Message'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: authorCtrl,
                      decoration: const InputDecoration(labelText: 'Posted by'),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pin to top'),
                      value: pin,
                      onChanged: (value) => setSheetState(() => pin = value),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        if (titleCtrl.text.trim().isEmpty ||
                            messageCtrl.text.trim().isEmpty) {
                          return;
                        }
                        controller.addAnnouncement(
                          title: titleCtrl.text,
                          message: messageCtrl.text,
                          author: authorCtrl.text.isEmpty
                              ? 'Committee'
                              : authorCtrl.text,
                          isPinned: pin,
                        );
                        Navigator.pop(sheetContext);
                      },
                      child: const Text('Publish update'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final items = controller.announcements;

    return Scaffold(
      appBar: AppBar(title: const Text('Updates')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-announcements',
        onPressed: () => _openPostSheet(context),
        icon: const Icon(Icons.campaign_outlined),
        label: const Text('Post update'),
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.campaign_outlined,
              title: 'No updates posted yet',
              subtitle: 'Share road closures, shifts, or reminders.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (item.isPinned) ...[
                              Icon(Icons.push_pin,
                                  size: 16, color: colors.tertiary),
                              const SizedBox(width: 4),
                              Text(
                                'Pinned',
                                style: TextStyle(
                                  color: colors.tertiary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                              const Spacer(),
                            ] else
                              const Spacer(),
                            IconButton(
                              tooltip: item.isPinned ? 'Unpin' : 'Pin',
                              icon: Icon(
                                item.isPinned
                                    ? Icons.push_pin
                                    : Icons.push_pin_outlined,
                              ),
                              onPressed: () =>
                                  controller.toggleAnnouncementPin(item.id),
                            ),
                            IconButton(
                              tooltip: 'Delete update',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () {
                                controller.deleteAnnouncement(item.id);
                                showUndoDeleteSnackBar(
                                  context,
                                  label: item.title,
                                  onUndo: () =>
                                      controller.restoreAnnouncement(item),
                                );
                              },
                            ),
                          ],
                        ),
                        Text(
                          item.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(item.message),
                        const SizedBox(height: 10),
                        Text(
                          '${item.author} • ${item.timestampLabel}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

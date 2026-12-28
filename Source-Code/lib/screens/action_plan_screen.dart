import 'package:material_ui/material_ui.dart';
import '../models/worry.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/pastel_background.dart';

class ActionPlanScreen extends StatelessWidget {
  const ActionPlanScreen({super.key, required this.controller});

  final WorryController controller;

  Future<void> _showAddStepDialog(BuildContext context) async {
    final worries = controller.worries;
    if (worries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Park a worry first, then attach action steps.')),
      );
      return;
    }

    final textCtrl = TextEditingController();
    var selectedWorry = worries.first;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('New Action Step'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: textCtrl,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'e.g., Outline the first section for 10 min',
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<Worry>(
                initialValue: selectedWorry,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Linked Worry'),
                items: worries
                    .take(15)
                    .map(
                      (w) => DropdownMenuItem(
                        value: w,
                        child: Text(
                          w.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => selectedWorry = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final title = textCtrl.text.trim();
                if (title.isEmpty) return;
                await controller.addActionStep(
                  worryId: selectedWorry.id,
                  title: title,
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Add Step'),
            ),
          ],
        ),
      ),
    );
    textCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final steps = controller.actionSteps;
        final done = controller.completedActionStepsCount;
        final total = controller.totalActionStepsCount;
        final ratio = total == 0 ? 0.0 : done / total;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final theme = Theme.of(context);
        final guidance = controller.aiService.uncontrollableGuidance();

        return Scaffold(
          appBar: AppBar(title: const Text('Action Plan')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddStepDialog(context),
            icon: const Icon(Icons.add_task_rounded),
            label: const Text('Add Step'),
          ),
          body: PastelBackground(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Action Progress',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '$done / $total done',
                              style: const TextStyle(
                                color: AppColors.sage,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 10,
                            backgroundColor: isDark
                                ? AppColors.borderDark
                                : AppColors.sageSoft,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.sage,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (steps.isEmpty)
                  const EmptyStateCard(
                    icon: Icons.checklist_rounded,
                    title: 'No action steps yet',
                    message:
                        'Convert controllable worries into tiny, doable tasks during your Worry Window or with the AI Companion.',
                  )
                else ...[
                  Text(
                    'Your Tasks',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final step in steps) ...[
                    Builder(
                      builder: (_) {
                        final parent = controller.worries
                            .where((w) => w.id == step.worryId)
                            .firstOrNull;
                        return Card(
                          child: CheckboxListTile(
                            value: step.isCompleted,
                            onChanged: (_) =>
                                controller.toggleActionStep(step.id),
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              step.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: step.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: parent != null
                                ? Text(
                                    'From: ${parent.text}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  )
                                : null,
                            secondary: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 20),
                              onPressed: () =>
                                  controller.deleteActionStep(step.id),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
                const SizedBox(height: 20),
                Card(
                  color: isDark
                      ? const Color(0xFF262238)
                      : AppColors.lavenderSoft.withValues(alpha: 0.7),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.spa_outlined,
                              color: AppColors.lavender,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "When you can't control it",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final tip in guidance)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('•  '),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: isDark
                                          ? AppColors.inkDark
                                          : AppColors.inkLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

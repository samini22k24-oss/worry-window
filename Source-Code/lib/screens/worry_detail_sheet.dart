import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/worry.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import 'reflection_sheet.dart';
import 'worry_entry_sheet.dart';

Future<void> showWorryDetailSheet(
  BuildContext context,
  WorryController controller,
  Worry worry,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => WorryDetailSheet(
      controller: controller,
      worryId: worry.id,
    ),
  );
}

class WorryDetailSheet extends StatefulWidget {
  const WorryDetailSheet({
    super.key,
    required this.controller,
    required this.worryId,
  });

  final WorryController controller;
  final String worryId;

  @override
  State<WorryDetailSheet> createState() => _WorryDetailSheetState();
}

class _WorryDetailSheetState extends State<WorryDetailSheet> {
  final TextEditingController _stepController = TextEditingController();

  @override
  void dispose() {
    _stepController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(Worry worry) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete worry?'),
        content: const Text(
          'This removes the worry and its linked action steps permanently from your device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await widget.controller.deleteWorry(worry.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final worry = widget.controller.worries
            .where((w) => w.id == widget.worryId)
            .firstOrNull;
        if (worry == null) {
          return const SizedBox.shrink();
        }
        final steps = widget.controller.stepsForWorry(worry.id);
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final theme = Theme.of(context);
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.bgLight,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(22, 14, 22, 24 + bottomInset),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: worry.category.softColor(isDark),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            worry.category.icon,
                            size: 14,
                            color: worry.category.color,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            worry.category.label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: worry.category.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                        showWorryEntrySheet(
                          context,
                          widget.controller,
                          existing: worry,
                        );
                      },
                      tooltip: 'Edit',
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      onPressed: () => _confirmDelete(worry),
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  worry.text,
                  style: theme.textTheme.titleLarge?.copyWith(height: 1.35),
                ),
                const SizedBox(height: 6),
                Text(
                  '${DateFormat('MMM d, yyyy • h:mm a').format(worry.createdAt)} • Intensity ${worry.intensity}/5 • ${worry.isControllable ? 'Controllable' : 'Outside control'}',
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                ),
                const SizedBox(height: 18),
                Text('Status', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    WorryStatus.resolved,
                    WorryStatus.unresolved,
                    WorryStatus.actionPlan,
                  ].map((st) {
                    final active = worry.status == st;
                    return ChoiceChip(
                      selected: active,
                      onSelected: (_) =>
                          widget.controller.setWorryStatus(worry.id, st),
                      avatar: Icon(st.icon, size: 16, color: st.color),
                      label: Text(st.label),
                      selectedColor: st.color.withValues(alpha: 0.18),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                // AI Reframe Preview / Trigger
                if (worry.reframedThought != null &&
                    worry.reframedThought!.isNotEmpty)
                  Card(
                    color: isDark
                        ? const Color(0xFF212B2B)
                        : AppColors.sageSoft.withValues(alpha: 0.8),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Balanced Perspective',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.sage,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(worry.reframedThought!),
                        ],
                      ),
                    ),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: () async {
                      final analysis =
                          widget.controller.aiService.analyze(
                        worry.text,
                        category: worry.category,
                      );
                      await widget.controller.updateWorry(
                        worry.copyWith(
                          reframedThought: analysis.balancedPerspective,
                        ),
                      );
                    },
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text('Generate Calm Reframe'),
                  ),
                const SizedBox(height: 18),
                // Reality check reflection
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.fact_check_outlined,
                      color: worry.outcome == WorryOutcome.notReviewed
                          ? AppColors.peach
                          : worry.outcome.color,
                    ),
                    title: Text(
                      worry.outcome == WorryOutcome.notReviewed
                          ? 'Did this worry actually happen?'
                          : 'Outcome: ${worry.outcome.label}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      worry.reflectionNote?.isNotEmpty == true
                          ? worry.reflectionNote!
                          : 'Tap to record what actually happened.',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showReflectionSheet(
                      context,
                      widget.controller,
                      worry,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                // Action Steps
                Text('Action Steps', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                for (final s in steps)
                  CheckboxListTile(
                    value: s.isCompleted,
                    onChanged: (_) =>
                        widget.controller.toggleActionStep(s.id),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      s.title,
                      style: TextStyle(
                        decoration:
                            s.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    secondary: IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () =>
                          widget.controller.deleteActionStep(s.id),
                    ),
                  ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _stepController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Add a small practical step...',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: () async {
                        final text = _stepController.text.trim();
                        if (text.isEmpty) return;
                        await widget.controller.addActionStep(
                          worryId: worry.id,
                          title: text,
                        );
                        _stepController.clear();
                      },
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
                if (!worry.isControllable) ...[
                  const SizedBox(height: 14),
                  Card(
                    color: isDark
                        ? const Color(0xFF28243A)
                        : AppColors.lavenderSoft,
                    child: const Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'Since part of this feels outside your control, try pairing it with 2 minutes of gentle breathing and letting the rest wait.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

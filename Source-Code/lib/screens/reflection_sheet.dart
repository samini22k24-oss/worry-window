import 'package:material_ui/material_ui.dart';
import '../models/worry.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';

Future<void> showReflectionSheet(
  BuildContext context,
  WorryController controller,
  Worry worry,
) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ReflectionSheet(controller: controller, worry: worry),
  );
}

class ReflectionSheet extends StatefulWidget {
  const ReflectionSheet({
    super.key,
    required this.controller,
    required this.worry,
  });

  final WorryController controller;
  final Worry worry;

  @override
  State<ReflectionSheet> createState() => _ReflectionSheetState();
}

class _ReflectionSheetState extends State<ReflectionSheet> {
  late WorryOutcome _outcome;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _outcome = widget.worry.outcome == WorryOutcome.notReviewed
        ? WorryOutcome.didNotHappen
        : widget.worry.outcome;
    _noteController = TextEditingController(
      text: widget.worry.reflectionNote ?? '',
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
            const SizedBox(height: 16),
            Text(
              'Did this worry actually happen?',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? AppColors.cardDark : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
              child: Text(
                '"${widget.worry.text}"',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 18),
            _OutcomeOption(
              title: "Didn't Happen",
              subtitle: 'The feared outcome never came true.',
              icon: Icons.verified_outlined,
              color: AppColors.sage,
              selected: _outcome == WorryOutcome.didNotHappen,
              onTap: () => setState(() => _outcome = WorryOutcome.didNotHappen),
            ),
            const SizedBox(height: 10),
            _OutcomeOption(
              title: 'Partially Happened',
              subtitle: 'A smaller or more manageable version happened.',
              icon: Icons.balance_rounded,
              color: AppColors.sky,
              selected: _outcome == WorryOutcome.partiallyHappened,
              onTap: () =>
                  setState(() => _outcome = WorryOutcome.partiallyHappened),
            ),
            const SizedBox(height: 10),
            _OutcomeOption(
              title: 'Happened',
              subtitle: 'It occurred — and notice how you handled it.',
              icon: Icons.flag_outlined,
              color: AppColors.peach,
              selected: _outcome == WorryOutcome.happened,
              onTap: () => setState(() => _outcome = WorryOutcome.happened),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Short reflection (optional)',
                hintText: 'What actually happened? What did you learn?',
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  await widget.controller.recordOutcome(
                    worryId: widget.worry.id,
                    outcome: _outcome,
                    note: _noteController.text,
                  );
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reflection saved to your insights.'),
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text('Save Reflection'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutcomeOption extends StatelessWidget {
  const _OutcomeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? color : Colors.grey.withValues(alpha: 0.25),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 12.5,
                        ),
                  ),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle_rounded, color: color),
          ],
        ),
      ),
    );
  }
}

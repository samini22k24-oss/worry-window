import 'package:material_ui/material_ui.dart';
import '../models/worry.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';

Future<void> showWorryEntrySheet(
  BuildContext context,
  WorryController controller, {
  Worry? existing,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => WorryEntrySheet(
      controller: controller,
      existing: existing,
    ),
  );
}

class WorryEntrySheet extends StatefulWidget {
  const WorryEntrySheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final WorryController controller;
  final Worry? existing;

  @override
  State<WorryEntrySheet> createState() => _WorryEntrySheetState();
}

class _WorryEntrySheetState extends State<WorryEntrySheet> {
  late final TextEditingController _textController;
  late WorryCategory _category;
  late int _intensity;
  late bool _isControllable;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _textController = TextEditingController(text: e?.text ?? '');
    _category = e?.category ?? WorryCategory.personal;
    _intensity = e?.intensity ?? 3;
    _isControllable = e?.isControllable ?? true;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _textController.text.trim();
    if (text.length < 3) {
      setState(() => _error = 'Write a short sentence about what is on your mind.');
      return;
    }

    if (widget.existing != null) {
      await widget.controller.updateWorry(
        widget.existing!.copyWith(
          text: text,
          category: _category,
          intensity: _intensity,
          isControllable: _isControllable,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Worry updated privately.')),
      );
    } else {
      final created = await widget.controller.addWorry(
        text: text,
        category: _category,
        intensity: _intensity,
        isControllable: _isControllable,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      final msg = created.isParked
          ? 'Safely parked until ${widget.controller.settings.windowTime.format(context)}. Let it rest for now.'
          : 'Saved privately for your active Worry Window.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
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
            Row(
              children: [
                Text(
                  widget.existing == null ? 'Park a Worry' : 'Edit Worry',
                  style: theme.textTheme.headlineMedium,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.sage.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_outline, size: 13, color: AppColors.sage),
                      SizedBox(width: 4),
                      Text(
                        'Private',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.sage,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Write it down once so your mind can let it wait until your 15-minute window.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _textController,
              maxLines: 4,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
              autofocus: widget.existing == null,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                hintText: 'What is worrying you right now?',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 18),
            Text('Category', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: WorryCategory.values.map((cat) {
                final selected = _category == cat;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => setState(() => _category = cat),
                  avatar: Icon(cat.icon, size: 16, color: cat.color),
                  label: Text(cat.label),
                  selectedColor: cat.softColor(isDark),
                  labelStyle: TextStyle(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? cat.color
                        : (isDark ? AppColors.inkDark : AppColors.inkLight),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text('Intensity', style: theme.textTheme.titleMedium),
                const Spacer(),
                Text(
                  '$_intensity / 5',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.lavender,
                  ),
                ),
              ],
            ),
            Slider(
              value: _intensity.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              activeColor: AppColors.lavender,
              label: '$_intensity',
              onChanged: (v) => setState(() => _intensity = v.round()),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isControllable,
              onChanged: (v) => setState(() => _isControllable = v),
              title: const Text(
                'Is part of this in my control?',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
              ),
              subtitle: Text(
                _isControllable
                    ? 'Great — we can turn this into practical action steps.'
                    : 'We can focus on calming & letting-go strategies.',
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.bookmark_added_rounded),
                label: Text(
                  widget.existing == null ? 'Park Worry Privately' : 'Save Changes',
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

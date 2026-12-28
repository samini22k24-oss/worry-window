import 'package:material_ui/material_ui.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/pastel_background.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.controller});

  final WorryController controller;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 19, minute: 0);
  bool _enableReminders = true;
  int _step = 0;

  late final AnimationController _fadeCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  )..forward();

  @override
  void dispose() {
    _nameController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _finish() async {
    await widget.controller.completeOnboarding(
      name: _nameController.text,
      windowTime: _selectedTime,
      enableReminders: _enableReminders,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: PastelBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeCtrl,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
              child: _step == 0
                  ? _buildIntroStep(theme, isDark)
                  : _buildSetupStep(theme, isDark),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroStep(ThemeData theme, bool isDark) {
    return Column(
      children: [
        const SizedBox(height: 24),
        Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            gradient: isDark
                ? AppColors.heroGradientDark
                : AppColors.heroGradientLight,
            borderRadius: BorderRadius.circular(34),
            boxShadow: [
              BoxShadow(
                color: AppColors.lavender.withValues(alpha: 0.28),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: const Icon(
            Icons.wb_twilight_rounded,
            color: Colors.white,
            size: 56,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'WorryWindow',
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppColors.lavender,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Your worries can wait.',
          style: theme.textTheme.headlineLarge?.copyWith(fontSize: 32),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        Text(
          "Don't worry all day. Give your worries just 15 minutes.",
          style: theme.textTheme.bodyLarge?.copyWith(
            color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 30),
        _FeaturePill(
          icon: Icons.bookmark_added_outlined,
          color: AppColors.lavender,
          text: 'Park intrusive thoughts privately all day',
        ),
        const SizedBox(height: 10),
        _FeaturePill(
          icon: Icons.timer_outlined,
          color: AppColors.sky,
          text: 'Review calmly in a dedicated 15-minute window',
        ),
        const SizedBox(height: 10),
        _FeaturePill(
          icon: Icons.checklist_rounded,
          color: AppColors.sage,
          text: 'Turn real worries into simple action steps',
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.buttonGradient,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.lavender.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () => setState(() => _step = 1),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text(
                'Get Started',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildSetupStep(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () => setState(() => _step = 0),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(height: 10),
        Text(
          'Set your calm rhythm',
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Choose a daily 15-minute time to review parked worries. You can change this anytime in Settings.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        Text(
          'What should we call you? (Optional)',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'e.g., Maya',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Daily 15-Minute Worry Window',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Card(
          child: InkWell(
            onTap: _pickTime,
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.lavender.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.lavender,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedTime.format(context),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '15 minutes daily',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Text(
                    'Change',
                    style: TextStyle(
                      color: AppColors.lavender,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            value: _enableReminders,
            onChanged: (v) => setState(() => _enableReminders = v),
            title: const Text(
              'Gentle daily reminder',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text(
              'Reminds you to postpone worries until your window.',
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 16,
              color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Private by default: all worries stay saved locally on your device.',
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _finish,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Enter WorryWindow',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceDark.withValues(alpha: 0.9)
            : Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

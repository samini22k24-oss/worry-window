import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/pastel_background.dart';
import 'action_plan_screen.dart';
import 'calm_tools_screen.dart';
import 'reflection_sheet.dart';
import 'settings_screen.dart';
import 'worry_entry_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final WorryController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration d) {
    if (d <= Duration.zero) return 'Open now';
    final hours = d.inHours;
    final mins = d.inMinutes.remainder(60);
    if (hours > 0) return '${hours}h ${mins}m left';
    return '${mins}m left';
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    final base = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    final name = widget.controller.settings.userName.trim();
    return name.isEmpty ? base : '$base, $name';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final quote = c.todaysQuote;
    final todayCount = c.todayWorries.length;
    final parkedCount = c.parkedWorries.length;
    final pendingReview = c.pendingReviewWorries;
    final windowOpen = c.isWindowCurrentlyOpen;
    final countdown = _formatCountdown(c.timeUntilWindow);
    final doneSteps = c.completedActionStepsCount;
    final totalSteps = c.totalActionStepsCount;
    final progressRatio =
        totalSteps == 0 ? (c.worries.isEmpty ? 0.0 : c.resolvedCount / c.worries.length) : doneSteps / totalSteps;

    return PastelBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting(),
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Your worries can wait.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CalmToolsScreen(controller: c),
                      ),
                    );
                  },
                  tooltip: 'Breathing & Calm',
                  icon: const Icon(Icons.air_rounded),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SettingsScreen(controller: c),
                      ),
                    );
                  },
                  tooltip: 'Settings',
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Hero Worry Window Card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: isDark
                    ? AppColors.heroGradientDark
                    : AppColors.heroGradientLight,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.lavender.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              windowOpen
                                  ? Icons.wb_sunny_rounded
                                  : Icons.schedule_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              windowOpen ? 'Window is Open!' : countdown,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        c.settings.windowTime.format(context),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Daily 15-Minute\nWorry Window',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    parkedCount == 0
                        ? 'Your mind is clear right now. Park worries whenever they show up.'
                        : '$parkedCount ${parkedCount == 1 ? 'worry is' : 'worries are'} safely parked until your window.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => c.setNavIndex(2),
                          icon: const Icon(Icons.play_arrow_rounded, size: 22),
                          label: const Text(
                            'Start Worry Window',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF5D50A6),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Metrics Grid
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.edit_note_rounded,
                    color: AppColors.lavender,
                    label: "Today's worries",
                    value: '$todayCount',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    icon: Icons.bookmark_added_outlined,
                    color: AppColors.sky,
                    label: 'Parked',
                    value: '$parkedCount',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    icon: Icons.check_circle_outline_rounded,
                    color: AppColors.sage,
                    label: 'Resolved',
                    value: '${c.resolvedCount}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Daily Progress Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Daily Progress',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.sage.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${c.sessionStreakDays}-day streak',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.sage,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progressRatio.clamp(0.0, 1.0),
                        minHeight: 9,
                        backgroundColor: isDark
                            ? AppColors.borderDark
                            : AppColors.lavenderSoft,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.sage,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      totalSteps > 0
                          ? '$doneSteps of $totalSteps action steps completed • Checked parked worries ${c.peekCountToday}x today'
                          : 'Checked parked worries ${c.peekCountToday}x today • Stay gentle and wait for your window.',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Quick Actions
            const SectionHeader(title: 'Quick Actions'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.add_circle_outline_rounded,
                    color: AppColors.lavender,
                    title: 'Park a Worry',
                    subtitle: 'Save & let go',
                    onTap: () => showWorryEntrySheet(context, c),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.checklist_rounded,
                    color: AppColors.sky,
                    title: 'Action Plan',
                    subtitle: '$doneSteps/$totalSteps done',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ActionPlanScreen(controller: c),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.chat_bubble_outline_rounded,
                    color: AppColors.peach,
                    title: 'AI Companion',
                    subtitle: 'Reframe & talk',
                    onTap: () => c.setNavIndex(3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickActionCard(
                    icon: Icons.self_improvement_rounded,
                    color: AppColors.sage,
                    title: 'Calm & Breathe',
                    subtitle: '2-min reset',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CalmToolsScreen(controller: c),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            if (pendingReview.isNotEmpty) ...[
              const SizedBox(height: 18),
              Card(
                color: isDark
                    ? const Color(0xFF28223D)
                    : AppColors.peachSoft.withValues(alpha: 0.9),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.peach,
                    foregroundColor: Colors.white,
                    child: Icon(Icons.fact_check_outlined),
                  ),
                  title: Text(
                    'Reflect on ${pendingReview.length} past ${pendingReview.length == 1 ? 'worry' : 'worries'}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Did they actually happen? Check reality vs. fear.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showReflectionSheet(
                    context,
                    c,
                    pendingReview.first,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 18),

            // Daily Motivational Message
            Card(
              color: isDark ? const Color(0xFF222933) : AppColors.sageSoft.withValues(alpha: 0.7),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: AppColors.sage,
                          size: 18,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'Daily Calm Note',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? const Color(0xFF8DD0BD) : AppColors.sage,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '"${quote.text}"',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(quote.subtitle, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: color),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 11.5,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 11.5,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

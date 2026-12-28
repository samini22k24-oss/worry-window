import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/worry.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/pastel_background.dart';
import 'worry_entry_sheet.dart';

class WorryWindowScreen extends StatefulWidget {
  const WorryWindowScreen({super.key, required this.controller});

  final WorryController controller;

  @override
  State<WorryWindowScreen> createState() => _WorryWindowScreenState();
}

class _WorryWindowScreenState extends State<WorryWindowScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late int _totalSeconds;
  late int _remainingSeconds;
  bool _running = false;
  bool _started = false;
  bool _completed = false;

  List<String> _queueIds = [];
  int _currentIndex = 0;
  int _reviewedThisSession = 0;
  int _resolvedThisSession = 0;
  int _actionThisSession = 0;

  late final AnimationController _ambientCtrl = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.controller.settings.windowDurationMinutes * 60;
    _remainingSeconds = _totalSeconds;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ambientCtrl.dispose();
    super.dispose();
  }

  void _startOrResume() {
    if (!_started) {
      _queueIds = widget.controller.parkedWorries.map((w) => w.id).toList();
      if (_queueIds.isEmpty) {
        _queueIds = widget.controller.worries
            .where((w) => w.status == WorryStatus.unresolved)
            .map((w) => w.id)
            .toList();
      }
      _currentIndex = 0;
      _reviewedThisSession = 0;
      _resolvedThisSession = 0;
      _actionThisSession = 0;
      _started = true;
      _completed = false;
    }

    setState(() => _running = true);
    _ambientCtrl.repeat(reverse: true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        _finishSession();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    _ambientCtrl.stop();
    setState(() => _running = false);
  }

  Future<void> _finishSession() async {
    _timer?.cancel();
    _ambientCtrl.stop();
    final elapsed = (_totalSeconds - _remainingSeconds).clamp(0, _totalSeconds);
    await widget.controller.saveSession(
      durationSeconds: elapsed == 0 ? 1 : elapsed,
      reviewedCount: _reviewedThisSession,
      resolvedCount: _resolvedThisSession,
      actionPlanCount: _actionThisSession,
    );
    if (!mounted) return;
    setState(() {
      _running = false;
      _completed = true;
    });
  }

  void _resetSession() {
    _timer?.cancel();
    _ambientCtrl.stop();
    _ambientCtrl.value = 0;
    setState(() {
      _totalSeconds = widget.controller.settings.windowDurationMinutes * 60;
      _remainingSeconds = _totalSeconds;
      _running = false;
      _started = false;
      _completed = false;
      _queueIds = [];
      _currentIndex = 0;
    });
  }

  Future<void> _handleDecision(Worry worry, WorryStatus newStatus) async {
    await widget.controller.setWorryStatus(worry.id, newStatus);
    if (newStatus == WorryStatus.actionPlan) {
      final analysis = widget.controller.aiService.analyze(
        worry.text,
        category: worry.category,
      );
      if (analysis.actionSteps.isNotEmpty) {
        await widget.controller.addActionStep(
          worryId: worry.id,
          title: analysis.actionSteps.first,
        );
      }
      _actionThisSession++;
    } else if (newStatus == WorryStatus.resolved) {
      _resolvedThisSession++;
    }
    _reviewedThisSession++;
    if (!mounted) return;
    setState(() {
      if (_currentIndex < _queueIds.length - 1) {
        _currentIndex++;
      }
    });
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_completed) {
      return _buildCompletionView(theme, isDark);
    }

    final currentWorry = (_started && _queueIds.isNotEmpty)
        ? widget.controller.worries
            .where((w) => w.id == _queueIds[_currentIndex])
            .firstOrNull
        : null;

    final progress =
        _totalSeconds == 0 ? 0.0 : 1 - (_remainingSeconds / _totalSeconds);

    return PastelBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Worry Window',
                        style: theme.textTheme.headlineMedium,
                      ),
                      Text(
                        'Give your worries just ${widget.controller.settings.windowDurationMinutes} focused minutes.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                if (_started)
                  TextButton(
                    onPressed: _finishSession,
                    child: const Text('End'),
                  ),
              ],
            ),
            const SizedBox(height: 24),

            // Animated calming timer ring
            Center(
              child: AnimatedBuilder(
                animation: _ambientCtrl,
                builder: (context, _) {
                  final pulse = _running ? _ambientCtrl.value * 12 : 0.0;
                  return Container(
                    width: 236 + pulse,
                    height: 236 + pulse,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.lavender.withValues(
                        alpha: _running ? 0.1 + _ambientCtrl.value * 0.07 : 0.08,
                      ),
                    ),
                    child: SizedBox(
                      width: 214,
                      height: 214,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(214, 214),
                            painter: _TimerRingPainter(
                              progress: progress,
                              trackColor: isDark
                                  ? AppColors.borderDark
                                  : Colors.white.withValues(alpha: 0.75),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formatTime(_remainingSeconds),
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _running
                                    ? 'Breathe & review calmly'
                                    : _started
                                        ? 'Paused'
                                        : 'Ready when you are',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // Controls: Start / Pause / Resume / End
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_running)
                  FilledButton.icon(
                    onPressed: _startOrResume,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(_started ? 'Resume' : 'Start Window'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 15,
                      ),
                    ),
                  )
                else
                  FilledButton.tonalIcon(
                    onPressed: _pause,
                    icon: const Icon(Icons.pause_rounded),
                    label: const Text('Pause'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 15,
                      ),
                    ),
                  ),
                if (_started) ...[
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _finishSession,
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('End'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 26),

            // One-worry-at-a-time review area
            if (!_started)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.filter_1_rounded,
                        color: AppColors.lavender,
                        size: 28,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.controller.parkedWorries.isEmpty
                            ? 'No parked worries waiting right now'
                            : '${widget.controller.parkedWorries.length} parked ${widget.controller.parkedWorries.length == 1 ? 'worry' : 'worries'} ready for review',
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Once you press Start, we will show one worry at a time so you can resolve it, keep it, or convert it into an action step.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 14),
                      TextButton.icon(
                        onPressed: () =>
                            showWorryEntrySheet(context, widget.controller),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add a worry first'),
                      ),
                    ],
                  ),
                ),
              )
            else if (currentWorry == null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.spa_outlined,
                        color: AppColors.sage,
                        size: 32,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No more worries in this queue',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Use the remaining time to breathe slowly, or end your window early.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else
              _FocusedWorryCard(
                worry: currentWorry,
                index: _currentIndex,
                total: _queueIds.length,
                onPrevious: _currentIndex > 0
                    ? () => setState(() => _currentIndex--)
                    : null,
                onNext: _currentIndex < _queueIds.length - 1
                    ? () => setState(() => _currentIndex++)
                    : null,
                onDecision: (st) => _handleDecision(currentWorry, st),
                onReframe: () async {
                  final analysis = widget.controller.aiService.analyze(
                    currentWorry.text,
                    category: currentWorry.category,
                  );
                  await widget.controller.updateWorry(
                    currentWorry.copyWith(
                      reframedThought: analysis.balancedPerspective,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionView(ThemeData theme, bool isDark) {
    return PastelBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.sage,
                  size: 52,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Worry Window Complete',
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'You showed up for your worries gently. Now close the window and enjoy the rest of your day.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 26),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _SummaryCol(label: 'Reviewed', value: '$_reviewedThisSession'),
                      _SummaryCol(label: 'Resolved', value: '$_resolvedThisSession'),
                      _SummaryCol(label: 'Actions', value: '$_actionThisSession'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    _resetSession();
                    widget.controller.setNavIndex(0);
                  },
                  child: const Text('Return Home'),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _resetSession,
                child: const Text('Start Another Window'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FocusedWorryCard extends StatelessWidget {
  const _FocusedWorryCard({
    required this.worry,
    required this.index,
    required this.total,
    required this.onPrevious,
    required this.onNext,
    required this.onDecision,
    required this.onReframe,
  });

  final Worry worry;
  final int index;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final ValueChanged<WorryStatus> onDecision;
  final VoidCallback onReframe;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: worry.category.softColor(isDark),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    worry.category.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: worry.category.color,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${index + 1} of $total',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              worry.text,
              style: theme.textTheme.titleLarge?.copyWith(height: 1.35),
            ),
            if (worry.reframedThought != null &&
                worry.reframedThought!.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1F2B2A)
                      : AppColors.sageSoft.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Balanced view: ${worry.reframedThought!}',
                  style: const TextStyle(fontSize: 13.5, height: 1.35),
                ),
              ),
            ] else ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: onReframe,
                icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                label: const Text('Reframe this thought'),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => onDecision(WorryStatus.resolved),
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: const Text('Resolved'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => onDecision(WorryStatus.actionPlan),
                  icon: const Icon(Icons.checklist_rounded, size: 18),
                  label: const Text('Action Step'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onDecision(WorryStatus.unresolved),
                  icon: const Icon(Icons.hourglass_bottom_rounded, size: 18),
                  label: const Text('Unresolved'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left_rounded),
                  label: const Text('Previous'),
                ),
                TextButton.icon(
                  onPressed: onNext,
                  label: const Text('Next'),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCol extends StatelessWidget {
  const _SummaryCol({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.lavender,
              ),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _TimerRingPainter extends CustomPainter {
  _TimerRingPainter({required this.progress, required this.trackColor});

  final double progress;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);

    final active = Paint()
      ..shader = AppColors.heroGradientLight.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      (progress.clamp(0.0, 1.0)) * math.pi * 2,
      false,
      active,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

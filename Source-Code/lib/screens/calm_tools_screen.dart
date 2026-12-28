import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/relaxation_data.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/pastel_background.dart';

class CalmToolsScreen extends StatefulWidget {
  const CalmToolsScreen({super.key, required this.controller});

  final WorryController controller;

  @override
  State<CalmToolsScreen> createState() => _CalmToolsScreenState();
}

class _CalmToolsScreenState extends State<CalmToolsScreen> {
  BreathingPattern _pattern = RelaxationData.breathingPatterns.first;
  Timer? _timer;
  bool _running = false;
  int _phaseIndex = 0; // 0=inhale, 1=hold1, 2=exhale, 3=hold2
  int _phaseSecondsLeft = 4;
  int _completedCycles = 0;
  final Set<String> _checkedGrounding = {};

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<({String label, int seconds, double scale})> _phasesFor(
    BreathingPattern p,
  ) {
    return [
      (label: 'Breathe In', seconds: p.inhaleSeconds, scale: 1.0),
      if (p.holdAfterInhaleSeconds > 0)
        (label: 'Hold Gently', seconds: p.holdAfterInhaleSeconds, scale: 1.0),
      (label: 'Breathe Out', seconds: p.exhaleSeconds, scale: 0.56),
      if (p.holdAfterExhaleSeconds > 0)
        (label: 'Rest Softly', seconds: p.holdAfterExhaleSeconds, scale: 0.56),
    ];
  }

  void _selectPattern(BreathingPattern p) {
    _timer?.cancel();
    setState(() {
      _pattern = p;
      _running = false;
      _phaseIndex = 0;
      _phaseSecondsLeft = p.inhaleSeconds;
      _completedCycles = 0;
    });
  }

  void _toggleBreathing() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    final phases = _phasesFor(_pattern);
    setState(() {
      _running = true;
      _phaseSecondsLeft = phases[_phaseIndex].seconds;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final list = _phasesFor(_pattern);
      if (_phaseSecondsLeft > 1) {
        setState(() => _phaseSecondsLeft--);
      } else {
        setState(() {
          _phaseIndex = (_phaseIndex + 1) % list.length;
          if (_phaseIndex == 0) _completedCycles++;
          _phaseSecondsLeft = list[_phaseIndex].seconds;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final phases = _phasesFor(_pattern);
    final currentPhase = phases[_phaseIndex];
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Breathe & Relax')),
      body: PastelBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: RelaxationData.breathingPatterns.map((p) {
                  final selected = p.id == _pattern.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: selected,
                      onSelected: (_) => _selectPattern(p),
                      label: Text(p.name),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Text(
                      _pattern.subtitle,
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      height: 200,
                      child: Center(
                        child: AnimatedScale(
                          duration: Duration(
                            seconds: _running ? currentPhase.seconds : 1,
                          ),
                          curve: Curves.easeInOut,
                          scale: _running ? currentPhase.scale : 0.75,
                          child: Container(
                            width: 180,
                            height: 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: isDark
                                  ? AppColors.heroGradientDark
                                  : AppColors.heroGradientLight,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.lavender.withValues(alpha: 0.3),
                                  blurRadius: 32,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _running ? currentPhase.label : 'Ready',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _running ? '$_phaseSecondsLeft' : 'Tap Start',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontSize: _running ? 32 : 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Completed cycles: $_completedCycles / ${_pattern.recommendedCycles}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _toggleBreathing,
                      icon: Icon(
                        _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      ),
                      label: Text(_running ? 'Pause' : 'Start Breathing'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Calming Relaxation Techniques',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            for (final tech in RelaxationData.techniques) ...[
              Card(
                child: ExpansionTile(
                  shape: const Border(),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.sage.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.spa_outlined,
                      color: AppColors.sage,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    tech.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${tech.duration} • ${tech.summary}'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Column(
                        children: List.generate(tech.steps.length, (i) {
                          final key = '${tech.id}-$i';
                          final done = _checkedGrounding.contains(key);
                          return CheckboxListTile(
                            dense: true,
                            value: done,
                            onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _checkedGrounding.add(key);
                                } else {
                                  _checkedGrounding.remove(key);
                                }
                              });
                            },
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              tech.steps[i],
                              style: TextStyle(
                                decoration:
                                    done ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

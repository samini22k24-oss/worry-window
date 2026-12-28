import 'package:material_ui/material_ui.dart';
import '../models/worry.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/charts.dart';
import '../widgets/pastel_background.dart';
import 'reflection_sheet.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, required this.controller});

  final WorryController controller;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  bool _isMonthly = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final series = c.dailySeries(_isMonthly ? 30 : 7);
    final catCounts = c.categoryCounts;
    final total = c.worries.length;
    final pendingReview = c.pendingReviewWorries;

    final maxCat = catCounts.values.fold<int>(1, (a, b) => a > b ? a : b);

    return PastelBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            Text(
              'Insights & Progress',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'See how reality compares to what you worried about.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),

            // Top summary grid
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Total Worries',
                    value: '$total',
                    color: AppColors.lavender,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricCard(
                    label: 'Resolved',
                    value: '${c.resolvedCount}',
                    color: AppColors.sage,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: "Didn't Happen",
                    value: '${c.didNotHappenCount}',
                    color: AppColors.sky,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricCard(
                    label: 'Action Steps Done',
                    value: '${c.completedActionStepsCount}',
                    color: AppColors.peach,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Reality Check Donut
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Imagined vs. Actual Events',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        OutcomeDonutChart(
                          didNotHappen: c.didNotHappenCount,
                          partiallyHappened: c.partiallyHappenedCount,
                          happened: c.happenedCount,
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _LegendRow(
                                color: AppColors.sage,
                                label: "Didn't Happen",
                                count: c.didNotHappenCount,
                              ),
                              const SizedBox(height: 10),
                              _LegendRow(
                                color: AppColors.sky,
                                label: 'Partially Happened',
                                count: c.partiallyHappenedCount,
                              ),
                              const SizedBox(height: 10),
                              _LegendRow(
                                color: AppColors.peach,
                                label: 'Happened',
                                count: c.happenedCount,
                              ),
                              if (pendingReview.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: () => showReflectionSheet(
                                    context,
                                    c,
                                    pendingReview.first,
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  child: Text(
                                    'Review ${pendingReview.length} waiting →',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (c.reviewedCount > 0) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1F2B29)
                              : AppColors.sageSoft.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '${c.didNotHappenPercentage.round()}% of your reviewed worries did not happen at all.',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Weekly / Monthly Progress Chart
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _isMonthly ? 'Monthly Trend' : 'Weekly Progress',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: false, label: Text('7D')),
                            ButtonSegment(value: true, label: Text('30D')),
                          ],
                          selected: {_isMonthly},
                          onSelectionChanged: (sel) =>
                              setState(() => _isMonthly = sel.first),
                          showSelectedIcon: false,
                          style: ButtonStyle(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    WorryTrendChart(points: series, isMonthly: _isMonthly),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _MiniKey(
                          color: AppColors.lavender.withValues(alpha: 0.45),
                          label: 'Recorded',
                        ),
                        const SizedBox(width: 14),
                        const _MiniKey(
                          color: AppColors.sage,
                          label: 'Resolved / Action Plan',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Category Breakdown
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Worry Categories',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    for (final cat in WorryCategory.values) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: Row(
                          children: [
                            Icon(cat.icon, size: 16, color: cat.color),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 96,
                              child: Text(
                                cat.label,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: (catCounts[cat] ?? 0) / maxCat,
                                  minHeight: 8,
                                  backgroundColor: isDark
                                      ? AppColors.borderDark
                                      : cat.softColor(false),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    cat.color,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 24,
                              child: Text(
                                '${catCounts[cat] ?? 0}',
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.count,
  });

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: const TextStyle(fontSize: 12.5)),
        ),
        Text(
          '$count',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ],
    );
  }
}

class _MiniKey extends StatelessWidget {
  const _MiniKey({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

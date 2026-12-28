import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/worry.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/pastel_background.dart';
import '../widgets/worry_card.dart';
import 'action_plan_screen.dart';
import 'calm_tools_screen.dart';
import 'worry_detail_sheet.dart';
import 'worry_entry_sheet.dart';

class WorriesScreen extends StatefulWidget {
  const WorriesScreen({super.key, required this.controller});

  final WorryController controller;

  @override
  State<WorriesScreen> createState() => _WorriesScreenState();
}

class _WorriesScreenState extends State<WorriesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  WorryCategory? _categoryFilter;
  WorryStatus? _statusFilter;
  String _search = '';

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _requestPeekUnlock() async {
    final peeks = widget.controller.peekCountToday;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Wait for your window?'),
        content: Text(
          peeks == 0
              ? 'Your worries are safely parked until ${widget.controller.settings.windowTime.format(ctx)}. Postponing reduces daytime stress. Do you still want to peek?'
              : 'You have already checked your parked worries $peeks ${peeks == 1 ? 'time' : 'times'} today. Would you like to breathe instead, or unlock temporarily?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Parked'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Peek Once'),
          ),
        ],
      ),
    );
    if (proceed == true) {
      await widget.controller.recordPeekAndTemporarilyUnlock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final theme = Theme.of(context);

    return PastelBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'My Worries',
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ActionPlanScreen(controller: c),
                        ),
                      );
                    },
                    icon: const Icon(Icons.checklist_rounded, size: 18),
                    label: const Text('Actions'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TabBar(
                controller: _tabs,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                tabs: [
                  Tab(text: 'Parked (${c.parkedWorries.length})'),
                  Tab(text: 'History (${c.worries.length})'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _buildParkedTab(c),
                  _buildHistoryTab(c),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParkedTab(WorryController c) {
    final parked = c.parkedWorries;
    if (parked.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 16),
          EmptyStateCard(
            icon: Icons.wb_sunny_outlined,
            title: 'Your parking lot is clear',
            message:
                'When a worry pops up during the day, park it here and save it for your 15-minute window.',
            actionLabel: 'Park a Worry',
            onAction: () => showWorryEntrySheet(context, c),
          ),
          if (c.worries.isEmpty) ...[
            const SizedBox(height: 14),
            Center(
              child: TextButton.icon(
                onPressed: () => c.loadSampleData(),
                icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                label: const Text('Try with sample worries'),
              ),
            ),
          ],
        ],
      );
    }

    if (!c.canViewParkedWorries) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.lavender.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_clock_rounded,
                      color: AppColors.lavender,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '${parked.length} ${parked.length == 1 ? 'worry is' : 'worries are'} safely parked',
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your next Worry Window opens at ${c.settings.windowTime.format(context)}. To protect your peace, parked worries stay tucked away outside your scheduled time.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.sage.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Checked today: ${c.peekCountToday}x',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.sage,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CalmToolsScreen(controller: c),
                          ),
                        );
                      },
                      icon: const Icon(Icons.air_rounded),
                      label: const Text('Take a 1-Minute Breath'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _requestPeekUnlock,
                      icon: const Icon(Icons.visibility_outlined),
                      label: const Text('Unlock to Peek'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        if (!c.isWindowCurrentlyOpen)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              color: AppColors.peach.withValues(alpha: 0.15),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.visibility_outlined, color: AppColors.peach),
                title: const Text(
                  'Temporarily unlocked',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: TextButton(
                  onPressed: c.relockParkedWorries,
                  child: const Text('Re-lock'),
                ),
              ),
            ),
          ),
        for (final w in parked) ...[
          WorryCard(
            worry: w,
            actionCount: c.stepsForWorry(w.id).length,
            showDate: true,
            onTap: () => showWorryDetailSheet(context, c, w),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildHistoryTab(WorryController c) {
    // Only show reviewed/non-parked worries when parked worries are locked,
    // so users cannot bypass the parked lock via the History tab.
    final baseList = c.canViewParkedWorries
        ? c.worries
        : c.worries.where((w) => w.status != WorryStatus.parked).toList();

    final filtered = baseList.where((w) {
      if (_categoryFilter != null && w.category != _categoryFilter) {
        return false;
      }
      if (_statusFilter != null && w.status != _statusFilter) {
        return false;
      }
      if (_search.isNotEmpty &&
          !w.text.toLowerCase().contains(_search.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    // Group chronologically by calendar date
    final groups = <String, List<Worry>>{};
    final now = DateTime.now();
    for (final w in filtered) {
      final d = DateTime(w.createdAt.year, w.createdAt.month, w.createdAt.day);
      final today = DateTime(now.year, now.month, now.day);
      final diff = today.difference(d).inDays;
      final header = diff == 0
          ? 'Today'
          : diff == 1
              ? 'Yesterday'
              : DateFormat('EEEE, MMM d').format(w.createdAt);
      groups.putIfAbsent(header, () => []).add(w);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      children: [
        TextField(
          onChanged: (v) => setState(() => _search = v.trim()),
          decoration: const InputDecoration(
            hintText: 'Search worry history...',
            prefixIcon: Icon(Icons.search_rounded),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                selected: _categoryFilter == null,
                label: const Text('All Categories'),
                onSelected: (_) => setState(() => _categoryFilter = null),
              ),
              const SizedBox(width: 6),
              for (final cat in WorryCategory.values) ...[
                FilterChip(
                  selected: _categoryFilter == cat,
                  avatar: Icon(cat.icon, size: 15, color: cat.color),
                  label: Text(cat.label),
                  onSelected: (sel) =>
                      setState(() => _categoryFilter = sel ? cat : null),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                selected: _statusFilter == null,
                label: const Text('Any Status'),
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              const SizedBox(width: 6),
              for (final st in [
                WorryStatus.resolved,
                WorryStatus.unresolved,
                WorryStatus.actionPlan,
              ]) ...[
                ChoiceChip(
                  selected: _statusFilter == st,
                  label: Text(st.label),
                  onSelected: (sel) =>
                      setState(() => _statusFilter = sel ? st : null),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!c.canViewParkedWorries && c.parkedWorries.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              '${c.parkedWorries.length} parked ${c.parkedWorries.length == 1 ? 'worry is' : 'worries are'} hidden until your Worry Window.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ),
        if (groups.isEmpty)
          EmptyStateCard(
            icon: Icons.history_rounded,
            title: 'No worries match yet',
            message:
                'Past and reviewed worries appear here organized by date so you can reflect on what actually happened.',
            actionLabel: c.worries.isEmpty ? 'Park Your First Worry' : null,
            onAction:
                c.worries.isEmpty ? () => showWorryEntrySheet(context, c) : null,
          )
        else
          for (final entry in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                entry.key,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.lavender,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            for (final w in entry.value) ...[
              WorryCard(
                worry: w,
                actionCount: c.stepsForWorry(w.id).length,
                onTap: () => showWorryDetailSheet(context, c, w),
              ),
              const SizedBox(height: 10),
            ],
          ],
      ],
    );
  }
}

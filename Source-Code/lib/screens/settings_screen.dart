import 'package:material_ui/material_ui.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/pastel_background.dart';
import '../widgets/pin_lock_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final WorryController controller;

  Future<void> _editName(BuildContext context) async {
    final ctrl = TextEditingController(text: controller.settings.userName);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Your Name'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await controller.updateSettings(
                controller.settings.copyWith(userName: ctrl.text.trim()),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  Future<void> _pickWindowTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: controller.settings.windowTime,
    );
    if (picked == null) return;
    await controller.updateSettings(
      controller.settings.copyWith(
        windowHour: picked.hour,
        windowMinute: picked.minute,
      ),
    );
  }

  Future<void> _pickMotivationTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: controller.settings.motivationTime,
    );
    if (picked == null) return;
    await controller.updateSettings(
      controller.settings.copyWith(
        motivationHour: picked.hour,
        motivationMinute: picked.minute,
      ),
    );
  }

  Future<void> _setupPin(BuildContext context) async {
    String? firstPin;
    await Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (navCtx) => StatefulBuilder(
          builder: (ctx, setState) => PinLockScreen(
            title: firstPin == null ? 'Create Privacy PIN' : 'Confirm PIN',
            subtitle: firstPin == null
                ? 'Choose a 4-digit PIN to protect your private worries.'
                : 'Re-enter your 4-digit PIN to confirm.',
            onCancel: () => Navigator.pop(navCtx),
            onCompleted: (pin) async {
              if (firstPin == null) {
                setState(() => firstPin = pin);
                return null;
              }
              if (pin != firstPin) {
                setState(() => firstPin = null);
                return "PINs didn't match. Try again.";
              }
              await controller.enablePin(pin);
              if (navCtx.mounted) Navigator.pop(navCtx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Privacy PIN lock enabled.')),
                );
              }
              return null;
            },
          ),
        ),
      ),
    );
  }

  Future<void> _editBackendUrl(BuildContext context) async {
    final ctrl = TextEditingController(text: controller.effectiveBackendUrl);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Server URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                hintText: 'http://127.0.0.1:8081',
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Web: http://127.0.0.1:8081\nAndroid Emulator: http://10.0.2.2:8081\nPhone on Wi-Fi: http://<YOUR-PC-IP>:8081',
              style: TextStyle(fontSize: 12),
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
              await controller.updateSettings(
                controller.settings.copyWith(backendUrl: ctrl.text.trim()),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  Future<void> _confirmDeleteAll(BuildContext context) async {
    final first = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all personal data?'),
        content: const Text(
          'This permanently deletes every saved worry, action step, chat message, session record, and reflection from this device.',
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
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
    if (first != true) return;
    await controller.deleteAllData();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All personal data deleted.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.settings;
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: PastelBackground(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
              children: [
                _SectionLabel('Profile & Appearance'),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_outline_rounded),
                        title: const Text('Display Name'),
                        subtitle: Text(
                          s.userName.isEmpty ? 'Not set' : s.userName,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _editName(context),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.palette_outlined),
                        title: const Text('Theme'),
                        trailing: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode_outlined, size: 16),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode_outlined, size: 16),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.brightness_auto_outlined, size: 16),
                            ),
                          ],
                          selected: {s.themeMode},
                          showSelectedIcon: false,
                          onSelectionChanged: (sel) => controller.updateSettings(
                            s.copyWith(themeMode: sel.first),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                _SectionLabel('Worry Window & Reminders'),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.schedule_rounded),
                        title: const Text('Daily Worry Window Time'),
                        subtitle: Text(
                          '${s.windowTime.format(context)} • ${s.windowDurationMinutes} minutes',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _pickWindowTime(context),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        value: s.dailyReminderEnabled,
                        onChanged: (v) async {
                          if (v) {
                            await controller.requestNotificationPermission();
                          }
                          await controller.updateSettings(
                            s.copyWith(dailyReminderEnabled: v),
                          );
                        },
                        secondary: const Icon(Icons.notifications_outlined),
                        title: const Text('Daily Window Reminder'),
                        subtitle: const Text(
                          'Gentle alert when your 15 minutes begin.',
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      SwitchListTile(
                        value: s.motivationReminderEnabled,
                        onChanged: (v) async {
                          if (v) {
                            await controller.requestNotificationPermission();
                          }
                          await controller.updateSettings(
                            s.copyWith(motivationReminderEnabled: v),
                          );
                        },
                        secondary: const Icon(Icons.auto_awesome_outlined),
                        title: const Text('Motivational Reminder'),
                        subtitle: Text(
                          'Daily at ${s.motivationTime.format(context)}',
                        ),
                      ),
                      ListTile(
                        leading: const SizedBox(width: 24),
                        title: const Text('Change motivational time'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _pickMotivationTime(context),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.notifications_active_outlined),
                        title: const Text('Send Test Notification'),
                        subtitle: const Text(
                          'Check that reminders appear on this device.',
                        ),
                        onTap: () async {
                          await controller.requestNotificationPermission();
                          final ok = await controller.sendTestNotification();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Test notification sent!'
                                    : 'Notifications work on Android devices.',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                _SectionLabel('Backend Sync (Optional)'),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.dns_outlined),
                        title: const Text('Server URL'),
                        subtitle: Text(controller.effectiveBackendUrl),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _editBackendUrl(context),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.wifi_tethering_rounded),
                        title: const Text('Test Server Connection'),
                        subtitle: const Text('Verify /api/health responds.'),
                        onTap: () async {
                          final health = await controller.checkBackendHealth();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                health.ok
                                    ? '${health.message} (${health.worryCount} worries)'
                                    : health.message,
                              ),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.sync_rounded),
                        title: const Text('Sync Now'),
                        subtitle: Text(
                          s.lastSyncedAt == null
                              ? 'Manual opt-in backup & merge sync'
                              : 'Last synced: ${s.lastSyncedAt!.split('T').first}',
                        ),
                        onTap: () async {
                          final message = await controller.syncWithBackend();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(message)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                _SectionLabel('Privacy & Data'),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: s.pinEnabled,
                        onChanged: (v) async {
                          if (v) {
                            await _setupPin(context);
                          } else {
                            await controller.disablePin();
                          }
                        },
                        secondary: const Icon(Icons.lock_outline_rounded),
                        title: const Text('Privacy PIN Lock'),
                        subtitle: const Text(
                          'Require a 4-digit PIN to open WorryWindow.',
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.auto_awesome_rounded),
                        title: const Text('Load Sample Data'),
                        subtitle: const Text(
                          'Preview charts & reflections with realistic examples.',
                        ),
                        onTap: () async {
                          await controller.loadSampleData();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Sample worries loaded locally.'),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: Icon(
                          Icons.delete_forever_outlined,
                          color: theme.colorScheme.error,
                        ),
                        title: Text(
                          'Delete All Personal Data',
                          style: TextStyle(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTap: () => _confirmDeleteAll(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.sage.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: AppColors.sage,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Your privacy promise',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.sage,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'All worries, reflections, action steps, and conversations stay stored locally on your device. Your PIN is stored as a salted SHA-256 hash — never in plain text.',
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Text(
                    'WorryWindow v1.0.0',
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.lavender,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
      ),
    );
  }
}

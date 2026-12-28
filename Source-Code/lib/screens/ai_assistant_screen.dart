import 'package:material_ui/material_ui.dart';
import '../models/chat_message.dart';
import '../models/worry.dart';
import '../services/ai_companion_service.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/pastel_background.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key, required this.controller});

  final WorryController controller;

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _sending = false;

  static const _quickPrompts = [
    "I'm feeling overwhelmed today",
    'What if I fail my upcoming exam?',
    "My friend hasn't replied — maybe they're upset",
    "I can't control how tomorrow goes",
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    _inputCtrl.clear();
    setState(() => _sending = true);
    await widget.controller.sendChatMessage(trimmed);
    if (!mounted) return;
    setState(() => _sending = false);
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _addStepFromAi(String stepText) async {
    final c = widget.controller;
    String worryId;
    if (c.worries.isNotEmpty) {
      worryId = c.worries.first.id;
    } else {
      final created = await c.addWorry(
        text: 'Step from AI Companion: $stepText',
        category: WorryCategory.personal,
        parkImmediately: false,
      );
      worryId = created.id;
    }
    await c.addActionStep(worryId: worryId, title: stepText);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to your Action Plan!')),
    );
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear conversation?'),
        content: const Text(
          'This clears your chat messages with WorryWindow Companion.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await widget.controller.clearChat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.controller.messages;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return PastelBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: isDark
                          ? AppColors.heroGradientDark
                          : AppColors.heroGradientLight,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Care Companion',
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          'Safe, judgment-free thought reframing',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _confirmClear,
                    tooltip: 'Clear chat',
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ),

            // Non-diagnostic disclaimer bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDark.withValues(alpha: 0.85)
                      : Colors.white.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AiCompanionService.supportDisclaimer,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 11,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Messages list
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                itemCount: messages.length,
                itemBuilder: (context, i) => _MessageBubble(
                  message: messages[i],
                  onAddAction: _addStepFromAi,
                ),
              ),
            ),

            // Quick prompt chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _quickPrompts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => ActionChip(
                  label: Text(
                    _quickPrompts[i],
                    style: const TextStyle(fontSize: 12),
                  ),
                  onPressed: () => _send(_quickPrompts[i]),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Input bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      minLines: 1,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                        hintText: 'Express what you are feeling...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : () => _send(_inputCtrl.text),
                    style: IconButton.styleFrom(
                      padding: const EdgeInsets.all(14),
                      backgroundColor: AppColors.lavender,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.onAddAction,
  });

  final ChatMessage message;
  final ValueChanged<String> onAddAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.84,
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUser
              ? AppColors.lavender
              : message.isCrisisSupport
                  ? (isDark ? const Color(0xFF3A2429) : AppColors.blushSoft)
                  : (isDark ? AppColors.surfaceDark : Colors.white),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 6),
            bottomRight: Radius.circular(isUser ? 6 : 20),
          ),
          border: isUser
              ? null
              : Border.all(
                  color: message.isCrisisSupport
                      ? AppColors.blush
                      : (isDark ? AppColors.borderDark : AppColors.borderLight),
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: isUser
                    ? Colors.white
                    : (isDark ? AppColors.inkDark : AppColors.inkLight),
                fontSize: 14.5,
                height: 1.4,
              ),
            ),
            if (message.reframedThought != null &&
                message.reframedThought!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1F2B29)
                      : AppColors.sageSoft.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (message.thinkingPattern != null)
                      Text(
                        'Pattern noticed: ${message.thinkingPattern}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.sage,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      message.reframedThought!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5,
                        color: isDark ? AppColors.inkDark : AppColors.inkLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (message.suggestedActions.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Practical next steps (tap to save):',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.mutedDark : AppColors.mutedLight,
                ),
              ),
              const SizedBox(height: 6),
              for (final step in message.suggestedActions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: InkWell(
                    onTap: () => onAddAction(step),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sky.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.add_task_rounded,
                            size: 16,
                            color: AppColors.sky,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              step,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark
                                    ? AppColors.inkDark
                                    : AppColors.inkLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

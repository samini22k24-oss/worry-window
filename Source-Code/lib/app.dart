import 'package:material_ui/material_ui.dart';
import 'screens/main_shell.dart';
import 'screens/welcome_screen.dart';
import 'services/worry_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/pin_lock_screen.dart';

class WorryWindowApp extends StatefulWidget {
  const WorryWindowApp({super.key, this.controller});

  final WorryController? controller;

  @override
  State<WorryWindowApp> createState() => _WorryWindowAppState();
}

class _WorryWindowAppState extends State<WorryWindowApp>
    with WidgetsBindingObserver {
  late final WorryController _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = widget.controller ?? WorryController();
    if (!_controller.isLoaded) {
      _controller.initialize();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _controller.lockAppIfEnabled();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'WorryWindow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.settings.themeMode,
          home: _buildHome(),
        );
      },
    );
  }

  Widget _buildHome() {
    if (!_controller.isLoaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!_controller.settings.hasCompletedOnboarding) {
      return WelcomeScreen(controller: _controller);
    }
    if (_controller.settings.pinEnabled && !_controller.isUnlocked) {
      return PinLockScreen(
        title: 'WorryWindow is locked',
        subtitle: 'Enter your 4-digit privacy PIN to continue.',
        onCompleted: (pin) async {
          final ok = _controller.verifyAndUnlock(pin);
          return ok ? null : 'Incorrect PIN. Please try again.';
        },
      );
    }
    return MainShell(controller: _controller);
  }
}

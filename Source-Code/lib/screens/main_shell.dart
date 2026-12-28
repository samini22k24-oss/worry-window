import 'package:material_ui/material_ui.dart';
import '../services/worry_controller.dart';
import '../theme/app_theme.dart';
import 'ai_assistant_screen.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'worries_screen.dart';
import 'worry_entry_sheet.dart';
import 'worry_window_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.controller});

  final WorryController controller;

  @override
  Widget build(BuildContext context) {
    final index = controller.selectedNavIndex;

    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          HomeScreen(controller: controller),
          WorriesScreen(controller: controller),
          WorryWindowScreen(controller: controller),
          AiAssistantScreen(controller: controller),
          InsightsScreen(controller: controller),
        ],
      ),
      floatingActionButton: (index == 0 || index == 1)
          ? FloatingActionButton.extended(
              onPressed: () => showWorryEntrySheet(context, controller),
              backgroundColor: AppColors.lavender,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Park Worry'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: controller.setNavIndex,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks_rounded),
            label: 'Worries',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer_rounded),
            label: 'Window',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'AI Care',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}

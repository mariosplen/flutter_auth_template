import 'package:flutter_auth_template/core/l10n/build_context_extensions.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const AppTabs({required final StatefulNavigationShell tabs, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: tabs,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tabs.currentIndex,
        onTap: tabs.goBranch,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.article),
            label: context.l10n.postsTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: context.l10n.profileTab,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: context.l10n.settingsTab,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_auth_template/core/l10n/build_context_extensions.dart';
import 'package:go_router/go_router.dart';

/// The bottom navigation bar around the tabs. The items are in the same order
/// as the branches of the tabs route.
class const AppTabs({
  required final StatefulNavigationShell navigationShell,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navigationShell.currentIndex,
        onTap: navigationShell.goBranch,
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

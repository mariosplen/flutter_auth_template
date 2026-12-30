import 'package:flutter_auth_template/core/l10n/build_context_extensions.dart';
import 'package:flutter_auth_template/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:flutter_auth_template/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:flutter_auth_template/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class const AppTabs({required final StatefulNavigationShell tabs, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Created on every sign-in, so each user starts with fresh data.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<PostsCubit>()..load()),
        BlocProvider(create: (_) => sl<ProfileCubit>()..load()),
      ],
      child: Scaffold(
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
      ),
    );
  }
}

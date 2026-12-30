import 'package:flutter/widgets.dart';
import 'package:flutter_auth_template/core/app/presentation/screen/app.dart';
import 'package:flutter_auth_template/core/app/presentation/screen/app_tabs.dart';
import 'package:flutter_auth_template/features/auth/presentation/screen/sign_in_screen.dart';
import 'package:flutter_auth_template/features/auth/presentation/screen/sign_up_screen.dart';
import 'package:flutter_auth_template/features/posts/presentation/screen/create_post_screen.dart';
import 'package:flutter_auth_template/features/posts/presentation/screen/posts_screen.dart';
import 'package:flutter_auth_template/features/profile/presentation/screen/profile_screen.dart';
import 'package:flutter_auth_template/features/settings/presentation/screen/settings_screen.dart';
import 'package:go_router/go_router.dart';

part 'app_router.g.dart';

GoRouter createRouter({required bool Function() isSignedIn}) => GoRouter(
  initialLocation: const PostsRoute().location,
  routes: $appRoutes,
  redirect: (_, state) {
    final isSigningIn = [
      const SignInRoute().location,
      const SignUpRoute().location,
    ].contains(state.matchedLocation);

    if (!isSignedIn() && !isSigningIn) return const SignInRoute().location;
    if (isSignedIn() && isSigningIn) return const PostsRoute().location;
    return null;
  },
);

@TypedShellRoute<AppRoute>(
  routes: [
    TypedGoRoute<SignInRoute>(
      path: '/sign-in',
      routes: [TypedGoRoute<SignUpRoute>(path: 'sign-up')],
    ),
    TypedStatefulShellRoute<TabsRoute>(
      branches: [
        TypedStatefulShellBranch<PostsBranch>(
          routes: [
            TypedGoRoute<PostsRoute>(
              path: '/posts',
              routes: [TypedGoRoute<CreatePostRoute>(path: 'new')],
            ),
          ],
        ),
        TypedStatefulShellBranch<ProfileBranch>(
          routes: [TypedGoRoute<ProfileRoute>(path: '/profile')],
        ),
        TypedStatefulShellBranch<SettingsBranch>(
          routes: [TypedGoRoute<SettingsRoute>(path: '/settings')],
        ),
      ],
    ),
  ],
)
class const AppRoute() extends ShellRouteData {
  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      App(child: navigator);
}

class const SignInRoute() extends GoRouteData with $SignInRoute {
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SignInScreen();
}

class const SignUpRoute() extends GoRouteData with $SignUpRoute {
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SignUpScreen();
}

class const TabsRoute() extends StatefulShellRouteData {
  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => AppTabs(tabs: navigationShell);
}

class const PostsBranch() extends StatefulShellBranchData;

class const PostsRoute() extends GoRouteData with $PostsRoute {
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PostsScreen();
}

class const CreatePostRoute() extends GoRouteData with $CreatePostRoute {
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const CreatePostScreen();
}

class const ProfileBranch() extends StatefulShellBranchData;

class const ProfileRoute() extends GoRouteData with $ProfileRoute {
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProfileScreen();
}

class const SettingsBranch() extends StatefulShellBranchData;

class const SettingsRoute() extends GoRouteData with $SettingsRoute {
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsScreen();
}

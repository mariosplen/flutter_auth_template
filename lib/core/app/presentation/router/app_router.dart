import 'package:flutter/widgets.dart';
import 'package:flutter_auth_template/core/app/presentation/cubit/app_cubit.dart';
import 'package:flutter_auth_template/core/app/presentation/screen/app_tabs.dart';
import 'package:flutter_auth_template/features/auth/presentation/screen/sign_in_screen.dart';
import 'package:flutter_auth_template/features/auth/presentation/screen/sign_up_screen.dart';
import 'package:flutter_auth_template/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:flutter_auth_template/features/posts/presentation/screen/create_post_screen.dart';
import 'package:flutter_auth_template/features/posts/presentation/screen/posts_screen.dart';
import 'package:flutter_auth_template/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:flutter_auth_template/features/profile/presentation/screen/profile_screen.dart';
import 'package:flutter_auth_template/features/settings/presentation/screen/settings_screen.dart';
import 'package:flutter_auth_template/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

part 'app_router.g.dart';

/// Creates the router. Signed out users only see the sign-in routes, and
/// signed in users only see the others.
///
/// Call [GoRouter.refresh] when the user signs in or out.
GoRouter createRouter(AppCubit appCubit) => GoRouter(
  initialLocation: const PostsRoute().location,
  routes: $appRoutes,
  redirect: (_, state) {
    final signIn = const SignInRoute().location;
    final isSigningIn = state.uri.path.startsWith(signIn);
    return switch (appCubit.state.isSignedIn) {
      false when !isSigningIn => signIn,
      true when isSigningIn => const PostsRoute().location,
      _ => null,
    };
  },
  // Unknown links open the first screen.
  onException: (_, _, router) => router.go(const PostsRoute().location),
);

@TypedGoRoute<SignInRoute>(
  name: 'signIn',
  path: '/sign-in',
  routes: [TypedGoRoute<SignUpRoute>(name: 'signUp', path: 'sign-up')],
)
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

/// Provides the cubits that the signed-in routes share. It's created on every
/// sign-in, so each user starts with fresh data.
@TypedShellRoute<SignedInRoute>(
  routes: [
    TypedStatefulShellRoute<TabsRoute>(
      branches: [
        TypedStatefulShellBranch<PostsBranch>(
          routes: [
            TypedGoRoute<PostsRoute>(
              name: 'posts',
              path: '/posts',
              routes: [
                TypedGoRoute<CreatePostRoute>(name: 'createPost', path: 'new'),
              ],
            ),
          ],
        ),
        TypedStatefulShellBranch<ProfileBranch>(
          routes: [
            TypedGoRoute<ProfileRoute>(name: 'profile', path: '/profile'),
          ],
        ),
        TypedStatefulShellBranch<SettingsBranch>(
          routes: [
            TypedGoRoute<SettingsRoute>(name: 'settings', path: '/settings'),
          ],
        ),
      ],
    ),
  ],
)
class const SignedInRoute() extends ShellRouteData {
  static final GlobalKey<NavigatorState> $navigatorKey = GlobalKey();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<PostsCubit>()..load()),
          BlocProvider(create: (_) => sl<ProfileCubit>()..load()),
        ],
        child: navigator,
      );
}

/// Keeps every opened tab alive, so switching tabs does not reload them.
class const TabsRoute() extends StatefulShellRouteData {
  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => AppTabs(navigationShell: navigationShell);
}

class const PostsBranch() extends StatefulShellBranchData;

class const ProfileBranch() extends StatefulShellBranchData;

class const SettingsBranch() extends StatefulShellBranchData;

class const PostsRoute() extends GoRouteData with $PostsRoute {
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PostsScreen();
}

class const CreatePostRoute() extends GoRouteData with $CreatePostRoute {
  // Opens over the tabs, but still inside the shell with the cubits.
  static final GlobalKey<NavigatorState> $parentNavigatorKey =
      SignedInRoute.$navigatorKey;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const CreatePostScreen();
}

class const ProfileRoute() extends GoRouteData with $ProfileRoute {
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProfileScreen();
}

class const SettingsRoute() extends GoRouteData with $SettingsRoute {
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsScreen();
}

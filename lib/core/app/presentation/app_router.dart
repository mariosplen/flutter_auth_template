import 'package:flutter_auth_template/core/app/presentation/screen/app.dart';
import 'package:flutter_auth_template/core/app/presentation/screen/app_tabs.dart';
import 'package:flutter_auth_template/features/auth/presentation/screen/sign_in_screen.dart';
import 'package:flutter_auth_template/features/auth/presentation/screen/sign_up_screen.dart';
import 'package:flutter_auth_template/features/posts/presentation/screen/create_post_screen.dart';
import 'package:flutter_auth_template/features/posts/presentation/screen/posts_screen.dart';
import 'package:flutter_auth_template/features/profile/presentation/screen/profile_screen.dart';
import 'package:flutter_auth_template/features/settings/presentation/screen/settings_screen.dart';
import 'package:go_router/go_router.dart';

GoRouter createRouter({required bool Function() isSignedIn}) => GoRouter(
  initialLocation: '/posts',
  redirect: (_, state) {
    final isSigningIn = [
      '/sign-in',
      '/sign-in/sign-up',
    ].contains(state.matchedLocation);

    if (!isSignedIn() && !isSigningIn) return '/sign-in';
    if (isSignedIn() && isSigningIn) return '/posts';
    return null;
  },
  routes: [
    ShellRoute(
      builder: (_, _, child) => App(child: child),
      routes: [
        GoRoute(
          path: '/sign-in',
          builder: (_, _) => const SignInScreen(),
          routes: [
            GoRoute(path: 'sign-up', builder: (_, _) => const SignUpScreen()),
          ],
        ),
        StatefulShellRoute.indexedStack(
          builder: (_, _, tabs) => AppTabs(tabs: tabs),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/posts',
                  builder: (_, _) => const PostsScreen(),
                  routes: [
                    GoRoute(
                      path: 'new',
                      builder: (_, _) => const CreatePostScreen(),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (_, _) => const ProfileScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (_, _) => const SettingsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

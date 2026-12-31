import 'package:flutter_auth_template/core/app/presentation/cubit/app_cubit.dart';
import 'package:flutter_auth_template/core/app/presentation/cubit/app_state.dart';
import 'package:flutter_auth_template/core/error/async_value.dart';
import 'package:flutter_auth_template/core/l10n/build_context_extensions.dart';
import 'package:flutter_auth_template/features/auth/domain/entities/sign_up_result.dart';
import 'package:flutter_auth_template/features/auth/presentation/auth_failure_message.dart';
import 'package:flutter_auth_template/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter_auth_template/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

/// Wraps every screen, and keeps the app state and the router in sync with
/// auth.
class const App({required final Widget child, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Check for session changes on every auth state change.
        BlocListener<AuthCubit, AuthState>(
          listener: (context, _) =>
              context.read<AppCubit>().refreshIsSignedIn(),
        ),
        // Sign-in listener.
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (previous, current) => previous.signIn != current.signIn,
          listener: (context, state) {
            if (state.signIn case AsyncError(:final failure)) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(failure.authMessage(context.l10n))),
              );
            }
          },
        ),
        // Sign-up listener.
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (previous, current) => previous.signUp != current.signUp,
          listener: (context, state) {
            switch (state.signUp) {
              case AsyncData(value: ConfirmationRequired()):
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(context.l10n.confirmEmail)),
                );
                context.go('/login');
              case AsyncError(:final failure):
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(failure.authMessage(context.l10n))),
                );
              case _:
                break;
            }
          },
        ),
        // Ask for the notification permission after signing in.
        BlocListener<AppCubit, AppState>(
          listenWhen: (previous, current) =>
              !previous.isSignedIn && current.isSignedIn,
          listener: (_, _) => Permission.notification.request(),
        ),
        // Run the router's redirect again when the user signs in or out.
        BlocListener<AppCubit, AppState>(
          listenWhen: (previous, current) =>
              previous.isSignedIn != current.isSignedIn,
          listener: (context, _) => GoRouter.of(context).refresh(),
        ),
      ],
      child: child,
    );
  }
}

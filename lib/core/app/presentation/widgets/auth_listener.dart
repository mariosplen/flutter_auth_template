import 'package:flutter/material.dart';
import 'package:flutter_auth_template/core/app/presentation/cubit/app_cubit.dart';
import 'package:flutter_auth_template/core/app/presentation/cubit/app_state.dart';
import 'package:flutter_auth_template/core/app/presentation/router/app_router.dart';
import 'package:flutter_auth_template/core/error/async_value.dart';
import 'package:flutter_auth_template/core/l10n/build_context_extensions.dart';
import 'package:flutter_auth_template/features/auth/domain/entities/sign_up_result.dart';
import 'package:flutter_auth_template/features/auth/presentation/auth_failure_message.dart';
import 'package:flutter_auth_template/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter_auth_template/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Keeps the app state and the router in sync with auth, and shows the auth
/// messages.
///
/// It's above the router, so it uses [router] instead of the context to
/// navigate.
class const AuthListener({
  required final GoRouter router,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // Check for session changes on every auth state change.
        BlocListener<AuthCubit, AuthState>(
          listener: (context, _) => context.read<AppCubit>().checkSession(),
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
                router.go(const SignInRoute().location);
              case AsyncError(:final failure):
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(failure.authMessage(context.l10n))),
                );
              case _:
                break;
            }
          },
        ),
        // Run the redirect again, such as when the session expires.
        BlocListener<AppCubit, AppState>(
          listenWhen: (previous, current) =>
              previous.isSignedIn != current.isSignedIn,
          listener: (_, _) => router.refresh(),
        ),
      ],
      child: child,
    );
  }
}

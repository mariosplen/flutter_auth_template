import 'package:flutter_auth_template/core/app/presentation/cubit/app_cubit.dart';
import 'package:flutter_auth_template/core/app/presentation/cubit/app_state.dart';
import 'package:flutter_auth_template/core/error/async_value.dart';
import 'package:flutter_auth_template/core/l10n/build_context_extensions.dart';
import 'package:flutter_auth_template/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isSigningOut = context.select<AuthCubit, bool>(
      (cubit) => cubit.state.signOut is AsyncLoading,
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsTab)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.l10n.theme),
          const SizedBox(height: 8),
          SegmentedButton<AppThemeMode>(
            segments: [
              for (final themeMode in AppThemeMode.values)
                ButtonSegment(
                  value: themeMode,
                  label: Text(switch (themeMode) {
                    .system => context.l10n.themeSystem,
                    .light => context.l10n.themeLight,
                    .dark => context.l10n.themeDark,
                  }),
                ),
            ],
            selected: {
              context.select<AppCubit, AppThemeMode>(
                (cubit) => cubit.state.themeMode,
              ),
            },
            onSelectionChanged: (selection) =>
                context.read<AppCubit>().setThemeMode(selection.single),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: isSigningOut
                ? null
                : () => context.read<AuthCubit>().signOut(),
            child: isSigningOut
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.l10n.signOut),
          ),
        ],
      ),
    );
  }
}

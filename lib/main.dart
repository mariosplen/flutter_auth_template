import 'package:flutter/foundation.dart';
import 'package:flutter_auth_template/core/app/presentation/app_router.dart';
import 'package:flutter_auth_template/core/app/presentation/app_theme_mode_extensions.dart';
import 'package:flutter_auth_template/core/app/presentation/cubit/app_cubit.dart';
import 'package:flutter_auth_template/core/firebase/init_firebase.dart';
import 'package:flutter_auth_template/core/l10n/app_localizations.dart';
import 'package:flutter_auth_template/core/logging/talker.dart';
import 'package:flutter_auth_template/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:flutter_auth_template/injection_container.dart' as di;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kDebugMode) Bloc.observer = cubitLogger;
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      (await getApplicationSupportDirectory()).path,
    ),
  );

  await initFirebase();
  await di.init();

  final router = createRouter(
    isSignedIn: () => di.sl<AppCubit>().state.isSignedIn,
  );

  runApp(MainApp(router: router));
}

class const MainApp({required final GoRouter router, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: di.sl<AppCubit>()),
        BlocProvider.value(value: di.sl<AuthCubit>()),
      ],
      child: Builder(
        builder: (context) => MaterialApp.router(
          darkTheme: ThemeData(brightness: .dark),
          themeMode: context.select<AppCubit, ThemeMode>(
            (cubit) => cubit.state.themeMode.toThemeMode(),
          ),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
  }
}

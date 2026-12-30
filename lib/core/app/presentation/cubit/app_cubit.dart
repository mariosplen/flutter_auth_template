import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';
import 'package:flutter_auth_template/core/app/presentation/cubit/app_state.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

/// App-wide hydrated state.
class AppCubit(final SessionRepository _sessionRepository)
    extends HydratedCubit<AppState> {
  this : super(AppState(isSignedIn: _sessionRepository.session != null));

  void setThemeMode(AppThemeMode themeMode) =>
      emit(state.copyWith(themeMode: themeMode));

  /// Updates the AppCubit state to reflect whether we have a session stored in.
  void refreshIsSignedIn() =>
      emit(state.copyWith(isSignedIn: _sessionRepository.session != null));

  // Hydration replaces the constructor's state, so keep its isSignedIn value.
  @override
  AppState fromJson(Map<String, dynamic> json) =>
      AppState.fromJson(json).copyWith(isSignedIn: state.isSignedIn);

  @override
  Map<String, dynamic> toJson(AppState state) => state.toJson();
}

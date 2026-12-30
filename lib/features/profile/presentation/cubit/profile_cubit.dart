import 'package:flutter_auth_template/core/error/async_value.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_auth_template/features/profile/presentation/cubit/profile_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileCubit(final ProfileRepository _repository)
    extends Cubit<ProfileState> {
  this : super(const ProfileState());

  Future<void> load() async {
    if (state.profile case AsyncLoading()) return;
    emit(state.copyWith(profile: const AsyncLoading()));
    final result = await _repository.getProfile();
    // closed by a sign out during the request
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(profile: AsyncData(value)));
      case Err(:final failure):
        emit(state.copyWith(profile: AsyncError(failure)));
    }
  }
}

import 'package:flutter_auth_template/core/app/data/repositories/mock_session_repository.dart';
import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';
import 'package:flutter_auth_template/features/auth/data/repositories/mock_auth_repository.dart';
import 'package:flutter_auth_template/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_auth_template/features/posts/data/repositories/mock_posts_repository.dart';
import 'package:flutter_auth_template/features/posts/domain/repositories/posts_repository.dart';
import 'package:flutter_auth_template/features/profile/data/repositories/mock_profile_repository.dart';
import 'package:flutter_auth_template/features/profile/domain/repositories/profile_repository.dart';
import 'package:get_it/get_it.dart';

/// Registers mock repositories instead of the Supabase ones, so the app runs
/// offline with no setup. Used when the app is run with
/// `--dart-define=USE_MOCKS=true`.
void registerMockRepositories(GetIt sl) {
  sl
    ..registerLazySingleton<SessionRepository>(MockSessionRepository.new)
    ..registerLazySingleton<AuthRepository>(() => MockAuthRepository(sl()))
    ..registerLazySingleton<PostsRepository>(MockPostsRepository.new)
    ..registerLazySingleton<ProfileRepository>(MockProfileRepository.new);
}

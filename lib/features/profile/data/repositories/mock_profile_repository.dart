import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/profile/domain/entities/profile.dart';
import 'package:flutter_auth_template/features/profile/domain/repositories/profile_repository.dart';

/// Offline stand-in for the Supabase profile. Always returns the same user.
class MockProfileRepository() implements ProfileRepository {
  static const _latency = Duration(milliseconds: 500);

  @override
  Future<Result<Profile>> getProfile() async {
    await Future<void>.delayed(_latency);
    return Result.ok(
      Profile(
        id: 'mock-user',
        name: 'Mock User',
        email: 'mock.user@example.com',
        createdAt: DateTime(2026),
      ),
    );
  }
}

import 'package:flutter_auth_template/core/app/domain/entities/session.dart';
import 'package:flutter_auth_template/core/app/domain/repositories/session_repository.dart';

/// Keeps the session in memory only, so a mock run never touches the stored
/// session of a real one. Every launch starts signed out.
class MockSessionRepository() implements SessionRepository {
  @override
  Session? session;

  @override
  Future<void> load() async {}

  @override
  Future<void> save(Session session) async => this.session = session;

  @override
  Future<void> clear() async => session = null;
}

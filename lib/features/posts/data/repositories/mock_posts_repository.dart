import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/posts/domain/entities/post.dart';
import 'package:flutter_auth_template/features/posts/domain/repositories/posts_repository.dart';

/// Offline stand-in for the Supabase posts. New posts are kept in memory
/// until the app restarts.
class MockPostsRepository() implements PostsRepository {
  static const _latency = Duration(milliseconds: 500);

  final _posts = [
    Post(
      id: 'mock-post-2',
      title: 'Mock data',
      content: 'These posts come from MockPostsRepository.',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    Post(
      id: 'mock-post-1',
      title: 'Hello',
      content: 'The first mock post.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  @override
  Future<Result<List<Post>>> getPosts() async {
    await Future<void>.delayed(_latency);
    return Result.ok(List.of(_posts));
  }

  @override
  Future<Result<Post>> createPost({
    required String title,
    required String content,
  }) async {
    await Future<void>.delayed(_latency);
    final post = Post(
      id: 'mock-post-${_posts.length + 1}',
      title: title,
      content: content,
      createdAt: DateTime.now(),
    );
    _posts.insert(0, post);
    return Result.ok(post);
  }
}

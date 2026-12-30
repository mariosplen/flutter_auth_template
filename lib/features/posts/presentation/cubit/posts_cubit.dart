import 'package:flutter_auth_template/core/error/async_value.dart';
import 'package:flutter_auth_template/core/error/result.dart';
import 'package:flutter_auth_template/features/posts/domain/repositories/posts_repository.dart';
import 'package:flutter_auth_template/features/posts/presentation/cubit/posts_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PostsCubit(final PostsRepository _repository) extends Cubit<PostsState> {
  this : super(const PostsState());

  Future<void> load() async {
    if (state.posts case AsyncLoading()) return;
    emit(state.copyWith(posts: const AsyncLoading()));
    final result = await _repository.getPosts();
    // closed by a sign out during the request
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(posts: AsyncData(value)));
      case Err(:final failure):
        emit(state.copyWith(posts: AsyncError(failure)));
    }
  }

  Future<void> create({required String title, required String content}) async {
    if (state.createPost case AsyncLoading()) return;

    if (state.posts case AsyncData(value: final current)) {
      emit(state.copyWith(createPost: const AsyncLoading()));
      final result = await _repository.createPost(
        title: title,
        content: content,
      );
      // closed by a sign out during the request
      if (isClosed) return;
      switch (result) {
        case Ok(value: final post):
          emit(
            state.copyWith(
              createPost: AsyncData(post),
              posts: AsyncData([post, ...current]),
            ),
          );
        case Err(:final failure):
          emit(state.copyWith(createPost: AsyncError(failure)));
      }
    }
  }
}

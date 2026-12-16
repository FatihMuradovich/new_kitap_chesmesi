part of 'authors_cubit.dart';

sealed class AuthorsState {
  const AuthorsState();
}

final class AuthorsInitial extends AuthorsState {
  const AuthorsInitial();
}

final class AuthorsLoading extends AuthorsState {
  const AuthorsLoading();
}

final class AuthorsLoaded extends AuthorsState {
  final List<AuthorModel> authors;
  final bool hasMore;
  final bool isLoadingMore;

  const AuthorsLoaded({
    required this.authors,
    required this.hasMore,
    this.isLoadingMore = false,
  });

  AuthorsLoaded copyWith({bool? isLoadingMore}) {
    return AuthorsLoaded(
      authors: authors,
      hasMore: hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final class AuthorsError extends AuthorsState {
  final Object error;

  const AuthorsError(this.error);
}

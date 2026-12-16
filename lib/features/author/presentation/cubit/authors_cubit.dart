import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/domain/repository/author_repository.dart';

part 'authors_state.dart';

/// Yazarlar sayfası: yazarları [pageSize]'lık sayfalar halinde yükler.
class AuthorsCubit extends Cubit<AuthorsState> {
  static const int pageSize = 20;

  final AuthorRepository authorRepository;
  int _page = 1;

  AuthorsCubit({required this.authorRepository})
      : super(const AuthorsInitial());

  Future<void> fetchAuthors() async {
    emit(const AuthorsLoading());
    try {
      final authors = await _fetchPage(1);
      _page = 1;
      emit(AuthorsLoaded(
        authors: authors,
        hasMore: authors.length >= pageSize,
      ));
    } catch (e) {
      emit(AuthorsError(e));
    }
  }

  /// Sonraki sayfayı ekler. Liste bittiyse ya da bir yükleme sürüyorsa
  /// hiçbir şey yapmaz; hata olursa eldeki liste korunur.
  Future<void> loadMore() async {
    final current = state;
    if (current is! AuthorsLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    try {
      final next = await _fetchPage(_page + 1);
      _page++;
      emit(AuthorsLoaded(
        authors: [...current.authors, ...next],
        hasMore: next.length >= pageSize,
      ));
    } catch (_) {
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  /// Yükleme sürerken sayfadan çıkılırsa gelen yanıt sessizce bırakılır.
  @override
  void emit(AuthorsState state) {
    if (!isClosed) super.emit(state);
  }

  Future<List<AuthorModel>> _fetchPage(int page) =>
      authorRepository.getAuthors(page: page, limit: pageSize);
}

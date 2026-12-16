import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/domain/repository/author_repository.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/cubit/authors_cubit.dart';

List<AuthorModel> _authors(int count, {int startId = 1}) => List.generate(
      count,
      (i) => AuthorModel(id: startId + i, name: 'Yazar ${startId + i}'),
    );

/// Her sayfa için dönecek yanıtı [pages] belirler; istenen sayfalar
/// [requests] içinde `page:limit` olarak kaydedilir.
class _FakeAuthorRepository implements AuthorRepository {
  _FakeAuthorRepository(this.pages);

  final Map<int, FutureOr<List<AuthorModel>> Function()> pages;
  final List<String> requests = [];

  @override
  Future<List<AuthorModel>> getAuthors({int page = 1, int limit = 10}) async {
    requests.add('$page:$limit');
    return pages[page]!();
  }
}

void main() {
  test('İlk açılışta 1. sayfadan 20 yazar yüklenir', () async {
    final repo = _FakeAuthorRepository({1: () => _authors(20)});
    final cubit = AuthorsCubit(authorRepository: repo);

    await cubit.fetchAuthors();

    final state = cubit.state as AuthorsLoaded;
    expect(state.authors, hasLength(20));
    expect(state.hasMore, isTrue);
    expect(repo.requests, ['1:20']);
  });

  test('Kaydırınca sonraki 20 yazar listeye eklenir', () async {
    final repo = _FakeAuthorRepository({
      1: () => _authors(20),
      2: () => _authors(20, startId: 21),
    });
    final cubit = AuthorsCubit(authorRepository: repo);
    await cubit.fetchAuthors();

    await cubit.loadMore();

    final state = cubit.state as AuthorsLoaded;
    expect(state.authors.map((a) => a.id), List.generate(40, (i) => i + 1));
    expect(repo.requests, ['1:20', '2:20']);
  });

  test('20 yazardan az gelirse liste biter, yeni istek atılmaz', () async {
    final repo = _FakeAuthorRepository({
      1: () => _authors(20),
      2: () => _authors(5, startId: 21),
    });
    final cubit = AuthorsCubit(authorRepository: repo);
    await cubit.fetchAuthors();
    await cubit.loadMore();

    await cubit.loadMore();

    expect((cubit.state as AuthorsLoaded).hasMore, isFalse);
    expect(repo.requests, ['1:20', '2:20']);
  });

  test('Arka arkaya kaydırmada aynı sayfa iki kez istenmez', () async {
    final page2 = Completer<List<AuthorModel>>();
    final repo = _FakeAuthorRepository({
      1: () => _authors(20),
      2: () => page2.future,
    });
    final cubit = AuthorsCubit(authorRepository: repo);
    await cubit.fetchAuthors();

    final first = cubit.loadMore();
    final second = cubit.loadMore();
    page2.complete(_authors(20, startId: 21));
    await Future.wait([first, second]);

    expect(repo.requests, ['1:20', '2:20']);
    expect((cubit.state as AuthorsLoaded).authors, hasLength(40));
  });

  test('Sonraki sayfa hata verirse eldeki liste korunur', () async {
    final repo = _FakeAuthorRepository({
      1: () => _authors(20),
      2: () => throw Exception('offline'),
    });
    final cubit = AuthorsCubit(authorRepository: repo);
    await cubit.fetchAuthors();

    await cubit.loadMore();

    final state = cubit.state as AuthorsLoaded;
    expect(state.authors, hasLength(20));
    expect(state.hasMore, isTrue);
    expect(state.isLoadingMore, isFalse);
  });

  test('İlk yükleme hata verirse hata durumu gösterilir', () async {
    final repo = _FakeAuthorRepository({1: () => throw Exception('offline')});
    final cubit = AuthorsCubit(authorRepository: repo);

    await cubit.fetchAuthors();

    expect(cubit.state, isA<AuthorsError>());
  });

  test('Yükleme sürerken sayfadan çıkılırsa hata fırlatılmaz', () async {
    final page1 = Completer<List<AuthorModel>>();
    final repo = _FakeAuthorRepository({1: () => page1.future});
    final cubit = AuthorsCubit(authorRepository: repo);

    final pending = cubit.fetchAuthors();
    await cubit.close();
    page1.complete(_authors(20));

    await expectLater(pending, completes);
  });

  test('Sonraki sayfa yüklenirken sayfadan çıkılırsa hata fırlatılmaz',
      () async {
    final page2 = Completer<List<AuthorModel>>();
    final repo = _FakeAuthorRepository({
      1: () => _authors(20),
      2: () => page2.future,
    });
    final cubit = AuthorsCubit(authorRepository: repo);
    await cubit.fetchAuthors();

    final pending = cubit.loadMore();
    await cubit.close();
    page2.complete(_authors(20, startId: 21));

    await expectLater(pending, completes);
  });
}

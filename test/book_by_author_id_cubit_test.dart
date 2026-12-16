import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/book/domain/model/book_model.dart';
import 'package:new_kitap_chesmesi/features/book/domain/repository/book_by_author_repository.dart';
import 'package:new_kitap_chesmesi/features/book/presentation/cubit/getBookByAuthorId/book_by_author_id_cubit.dart';

class _PendingRepository implements BookByAuthorRepository {
  final response = Completer<List<BookModel>>();

  @override
  Future<List<BookModel>> fetchBookByAuthorId(int authorId) => response.future;
}

void main() {
  test('Kitaplar yüklenirken sayfadan çıkılırsa hata fırlatılmaz', () async {
    final repo = _PendingRepository();
    final cubit = BookByAuthorIdCubit(bookByAuthorRepository: repo);

    final pending = cubit.fetchBookByAuthorId(1);
    await cubit.close();
    repo.response.complete(const []);

    await expectLater(pending, completes);
  });
}

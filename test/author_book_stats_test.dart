import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_book_stats.dart';
import 'package:new_kitap_chesmesi/features/book/domain/model/book_model.dart';

BookModel _book(String status, String rating) => BookModel(
      id: 1,
      name: 'Kitap',
      price: '10',
      status: status,
      rating: rating,
      createdAt: null,
      stock: 1,
      images: const [],
    );

void main() {
  test('Yalnızca satıştaki kitaplar sayılır ve ortalamaya girer', () {
    final stats = AuthorBookStats.from([
      _book('Available', '4'),
      _book('Available', '5'),
      _book('Finished', '1'),
    ]);

    expect(stats.count, 2);
    expect(stats.averageRating, 4.5);
  });

  test('Puanı olmayan kitaplar ortalamaya girmez', () {
    final stats = AuthorBookStats.from([
      _book('Available', '4'),
      _book('Available', '0'),
    ]);

    expect(stats.count, 2);
    expect(stats.averageRating, 4);
  });

  test('Hiçbir kitabın puanı yoksa ortalama yok', () {
    final stats = AuthorBookStats.from([_book('Available', '0')]);

    expect(stats.averageRating, isNull);
  });
}

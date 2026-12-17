import 'package:new_kitap_chesmesi/features/book/domain/model/book_model.dart';

/// Yazar sayfasındaki istatistikler; yalnızca satıştaki kitaplardan hesaplanır.
class AuthorBookStats {
  final int count;

  /// Puanı olan kitapların ortalaması; hiçbirinin puanı yoksa `null`.
  final double? averageRating;

  const AuthorBookStats({required this.count, this.averageRating});

  factory AuthorBookStats.from(List<BookModel> books) {
    final available = books
        .where((book) => book.status.toLowerCase() == 'available')
        .toList();
    final ratings = available
        .map((book) => book.ratingValue)
        .where((rating) => rating > 0)
        .toList();
    return AuthorBookStats(
      count: available.length,
      averageRating: ratings.isEmpty
          ? null
          : ratings.reduce((a, b) => a + b) / ratings.length,
    );
  }
}

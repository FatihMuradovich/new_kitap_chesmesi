import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';

void main() {
  test('API yanıtındaki yazar alanlarını okur, kitap sayısı yoksa null', () {
    final author = AuthorModel.fromMap({
      'id': 1,
      'name': 'Thomas Erikson',
      'desc': 'Swedish author',
      'image': '/uploads/author/a.webp',
    });

    expect(author.id, 1);
    expect(author.name, 'Thomas Erikson');
    expect(author.image, '/uploads/author/a.webp');
    expect(author.desc, 'Swedish author');
    expect(author.bookCount, isNull);
  });

  test('Backend bookCount gönderirse okunur', () {
    final author = AuthorModel.fromMap(
        {'id': 2, 'name': 'Carmine Gallo', 'image': null, 'bookCount': 3});

    expect(author.bookCount, 3);
    expect(author.image, isNull);
    expect(author.desc, isNull);
  });
}

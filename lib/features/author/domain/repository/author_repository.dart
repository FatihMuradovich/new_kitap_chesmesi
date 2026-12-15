import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';

abstract class AuthorRepository {
  Future<List<AuthorModel>> getAuthors({int limit = 10});
}

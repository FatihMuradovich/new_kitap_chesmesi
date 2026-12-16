import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';

abstract class AuthorRepository {
  Future<List<AuthorModel>> getAuthors({int page = 1, int limit = 10});
}

import 'package:new_kitap_chesmesi/features/author/data/data_source/author_data_source.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/domain/repository/author_repository.dart';

class AuthorRepositoryImpl implements AuthorRepository {
  final AuthorDataSource dataSource;

  AuthorRepositoryImpl({required this.dataSource});

  @override
  Future<List<AuthorModel>> getAuthors({int page = 1, int limit = 10}) =>
      dataSource.getAuthors(page: page, limit: limit);
}

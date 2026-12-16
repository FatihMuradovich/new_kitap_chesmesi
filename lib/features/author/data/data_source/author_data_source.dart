import 'package:new_kitap_chesmesi/core/network/dio_client.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';

class AuthorDataSource {
  final DioClient dioSetting;

  AuthorDataSource({required this.dioSetting});

  Future<List<AuthorModel>> getAuthors({
    required int page,
    required int limit,
  }) async {
    final response = await dioSetting.dio.get(
      '/author',
      queryParameters: {'page': page, 'limit': limit},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to load authors: ${response.statusCode}');
    }
    return (response.data['data'] as List)
        .map((author) => AuthorModel.fromMap(author))
        .toList();
  }
}

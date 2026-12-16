class AuthorModel {
  final int id;
  final String name;
  final String? image;
  final String? desc;

  /// API henüz göndermiyor; backend eklediğinde kendiliğinden dolar.
  final int? bookCount;

  const AuthorModel({
    required this.id,
    required this.name,
    this.image,
    this.desc,
    this.bookCount,
  });

  factory AuthorModel.fromMap(Map<String, dynamic> map) {
    return AuthorModel(
      id: map['id'] as int,
      name: map['name'] as String,
      image: map['image'] as String?,
      desc: map['desc'] as String?,
      bookCount: map['bookCount'] as int?,
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/widget/author_avatar.dart';

void main() {
  test('İki kelimelik addan iki baş harf alınır', () {
    expect(authorInitials('Maral Atmaca'), 'MA');
  });

  test('Üç kelimelik adda ilk iki kelime kullanılır', () {
    expect(authorInitials('Gabriel García Márquez'), 'GG');
  });

  test('Tek kelimelik ad ve fazla boşluklar', () {
    expect(authorInitials('  rumi  '), 'R');
  });

  test('Boş ya da yalnız boşluk olan adda baş harf yok', () {
    expect(authorInitials(''), '');
    expect(authorInitials('   '), '');
  });
}

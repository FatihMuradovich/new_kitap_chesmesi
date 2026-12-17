# Yazar detay sayfası — Claude Design "Awtor sahypasy"na uyarlama

## Kararlar (kullanıcı)
- Kitaplar 2 sütun, yalnızca satıştakiler, mevcut `BookItem` (tasarımdaki 3 sütun/soluk kitap reddedildi).
- Backend'de olmayanlar şimdilik yok: Yzarla, okuyan sayısı, ülke/yıl satırı, alıntılar, benzer yazarlar, paylaş, sıralama çipleri.

## Görünüm
- AppBar + fotoğrafın üst yarısı tek degrade: #445872 → #282846 (dikey, iki parçada kesintisiz). Başlık `l10n.author` ("Awtor"), beyaz.
- `AuthorAvatar` 112.w, 4px beyaz çerçeve + gölge; foto yoksa #445872 zemin, beyaz baş harfler (ilk iki kelimenin ilk harfi). Diğer ekranlarda kişi ikonu kalır.
- Ad 24.sp kalın ortalı.
- İstatistik kutusu (1px #EEEEEE, 14 yarıçap): "N kitap" (satıştaki sayısı), "★ x.x ortaça baha" (puanı > 0 olanların ortalaması, yoksa hücre yok). Yükleniyorken / satışta kitap yokken kutu yok.
- Hakkında: sola dayalı 14.sp #424242, 3 satır; taşarsa altında "Doly oka / Gysga gör" (#445872, 600). Boşsa yok.
- "Kitaplary · N" başlığı (N gri). Izgara aynı kalır.

## Yaklaşım
Tek yol: üst kısmı yeniden yaz, ızgara aynı. İstatistik hesabı saf sınıf `AuthorBookStats` (birim testli).

## l10n
`authorBookCountLabel` tr "kitap" / en "books" / ru "книг"; `averageRating` tr "ortaça baha" / en "avg. rating" / ru "средняя оценка";
`authorBooks` → tr "Kitaplary" / en "Books" / ru "Книги".

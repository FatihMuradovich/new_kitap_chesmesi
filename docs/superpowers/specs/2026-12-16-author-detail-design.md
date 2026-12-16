# Yazar detay sayfası — tasarım

## Amaç
Yazar kartına (ana sayfa ve Yazarlar sayfası) basınca: fotoğraf, "hakkında", yazarın kitapları.

## Kararlar
- Yazar listeden geçirilir (`AuthorDetailPage(author: AuthorModel)`); `AuthorModel.desc` eklenir.
  `/author/:id` kullanılmaz (çok dilli ham alanlar, gereksiz istek). — Yaklaşım A, seçildi.
  B (id ile çekmek) reddedildi: bugün derin bağlantı yok.
- Kitaplar: mevcut `BookByAuthorIdCubit` (`/book?authorIds=X`). `authorId` (tekil) API'de çalışmıyor.
  İsteğe `limit: 100` eklenir (varsayılan 10 kitapla kesiliyor).
- Tek kayan sayfa: ortada büyük yuvarlak foto (yoksa kişi ikonu), ad; `desc` doluysa `ReadMoreText`
  (5 satır, `l10n.readMore` / `l10n.showLess`); boşsa bölüm yok.
- Kitaplar `BookItem` ile 2 sütun ızgara; yalnızca `status == Available` (ana sayfa ile tutarlı).
- Kitap yüklenirken shimmer; hata → kitaplar bölümünde `ErrorRetryView`; boş → `l10n.authorHasNoBooks`.
- Başlık: yazar adı. Kitaplar başlığı `l10n.authorBooks`.

## Veri notu
322 yazarın 315'inde foto ve açıklama yok; çoğu sayfa ikon + ad + kitaplar olacak.

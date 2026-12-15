# Yazarlar sayfası — tasarım

## Amaç
Ana sayfadaki Yazarlar başlığının okuna basınca tüm yazarların iki sütunlu ızgarada
listelendiği sayfa. Yazar detay sayfası sonraki adım; kartlar şimdilik tıklanmaz.

## Kapsam
- `GET /author?page=N&limit=20`, sonsuz kaydırma. `hasMore = gelen >= 20` (BooksCubit ile aynı kural).
- Başlık: `l10n.authors`. İlk yükleme: shimmer; ilk hata: `ErrorRetryView`.
- Sonraki sayfa yüklenirken altta gösterge; hata olursa liste korunur, tekrar kaydırınca yeniden denenir.
- Kart: `AuthorItem`, `avatarSize` parametresi (ana sayfa 60.w varsayılan, ızgara ~100.w).

## Kapsam dışı
Arama (kullanıcı reddetti), kart tıklama, kitap sayısı (API vermiyor).

## Yaklaşımlar
1. **Ayrı AuthorsCubit + AuthorsPage, BooksPage desenine uygun — seçildi.**
2. HomeCubit'e eklemek — ana sayfa state'ini gereksiz büyütür.
3. Genel sayfalama altyapısı — tek sayfa için aşırı.

## Testler
AuthorsCubit: ilk sayfa; sonraki sayfa eklenir; <20 gelince hasMore=false ve yeni istek yok;
sonraki sayfa hatasında liste korunur.

# Ana sayfa: Yazarlar bölümü — tasarım

## Amaç
Ana sayfada "Täze gelen kitaplar"ın hemen altında, yana kaydırmalı bir **Yazarlar**
bölümü. İlk adım: sadece listeleme. Yazarlar sayfası ve yazar detay sayfası sonraki adımlar.

## Kapsam
- `GET /author?limit=10` → ilk 10 yazar.
- Kart: yuvarlak fotoğraf, altında ad (en fazla 2 satır, `…`), altında kitap sayısı.
- Kitap sayısı API'de yok → modelde `int? bookCount`; satır sadece değer gelirse görünür.
  Backend `bookCount` eklediğinde uygulama değişmeden görünür.
- Fotoğraf yoksa / yüklenemezse kişi ikonu.

## Kapsam dışı
- Kartlara ve bölüm başlığına tıklama (başlıkta ok ikonu şimdilik gizli).
- Yazarlar sayfası, yazar detay sayfası, sayfalama.
- Kitap sayısını her yazar için ayrı istekle hesaplamak (reddedildi).

## Yaklaşımlar
1. **HomeCubit'e eklemek — seçildi.** Paralel yükleme, shimmer, yenileme ve
   "hata veren bölüm gizlenir / hepsi başarısızsa hata ekranı" davranışı bedavaya gelir;
   diğer bölümlerle tutarlı.
2. Ayrı `AuthorCubit` — reddedildi: aynı yükleme/hata/yenileme mantığını tekrar yazmak gerekir.

## Yapı
- `lib/features/author/domain/model/author_model.dart` — `AuthorModel(id, name, image, bookCount?)`,
  `fromMap`. (`desc` detay sayfası adımında eklenir.)
- `lib/features/author/data/data_source/author_data_source.dart` — `getAuthors({int limit})`.
- `lib/features/author/domain/repository/author_repository.dart` + `data/repository/author_repository_impl.dart`.
- `lib/features/author/presentation/widget/author_item.dart` — kart widget'ı.
- `HomeCubit`: `AuthorRepository` enjekte edilir, `safeLoadList` ile paralel yüklenir;
  `HomeLoaded.authors` eklenir.
- `home_page.dart`: yeni kitaplar bölümünün altına `_buildAuthorSection`; liste boşsa gizli.
- `CustomHomeCategory.onTap` nullable olur; null ise ok ikonu gösterilmez.
- l10n: `authors` anahtarı (tr: "Awtorlar", en: "Authors", ru: "Авторы").
- DI: data source, repository kaydı; `HomeCubit`'e repository geçilir.

## Testler
- `AuthorModel.fromMap` (bookCount var/yok, image null).
- `home_cubit_test`: yazarlar yüklenir; yazar isteği hata verince diğer bölümler yine yüklenir.

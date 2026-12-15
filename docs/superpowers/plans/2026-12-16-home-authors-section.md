# Ana Sayfa Yazarlar Bölümü — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ana sayfada "Täze gelen kitaplar" altına, tıklanmayan, yana kaydırmalı 10 yazarlık bölüm.

**Architecture:** Yeni `features/author/` (model, data source, repository, kart widget'ı). `HomeCubit` `AuthorRepository` alır, yazarları diğer bölümlerle paralel `safeLoadList` ile yükler; `HomeLoaded.authors`.

**Tech Stack:** Flutter, flutter_bloc, get_it (`di`), Dio (`DioClient`), cached_network_image, flutter_screenutil, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-16-home-authors-section-design.md`

## Global Constraints
- Endpoint: `GET /author` with `queryParameters: {'limit': 10}`; liste `response.data['data']`.
- Görsel URL: `'${BaseUrl.baseUrl}${author.image}'` (BookItem ile aynı).
- Kitap sayısı satırı yalnızca `bookCount != null` ise.
- Kartlar ve başlık tıklanmaz; `CustomHomeCategory.onTap == null` → ok ikonu yok.
- l10n `authors`: tr "Awtorlar", en "Authors", ru "Авторы". Kitap sayısı: `authorBookCount` (`{count}` int) tr "{count} kitap", en "{count} books", ru "Книг: {count}".

## Review Focus
- `image` null / boş string → kişi ikonu, istek atılmaz (AuthorItem + model testi).
- Uzun ad → 2 satır, ellipsis.
- Yazar isteği hata verir → bölüm gizli, diğer bölümler görünür (HomeCubit testi).
- Yazar listesi boş → bölüm (başlık dahil) gizli.
- Dil değişince yeniden yükleme → yazarlar yeni dilde (mevcut `loadHomeData` yolu; language_reload_test derlenmeye devam eder).

---

### Task 1: AuthorModel + data source + repository + DI

**Files:**
- Create: `lib/features/author/domain/model/author_model.dart`
- Create: `lib/features/author/data/data_source/author_data_source.dart`
- Create: `lib/features/author/domain/repository/author_repository.dart`
- Create: `lib/features/author/data/repository/author_repository_impl.dart`
- Modify: `lib/app/di.dart` (data source + repository kaydı)
- Test: `test/author_model_test.dart`

**Interfaces — Produces:**
- `class AuthorModel { final int id; final String name; final String? image; final int? bookCount; factory AuthorModel.fromMap(Map<String, dynamic>); }` — Equatable değil, `const` ctor.
- `abstract class AuthorRepository { Future<List<AuthorModel>> getAuthors({int limit = 10}); }`
- `AuthorDataSource({required DioClient dioSetting})`, `Future<List<AuthorModel>> getAuthors({required int limit})`.

- [ ] Test: `fromMap` örnek JSON'dan `id/name/image` okur, `bookCount` null; `bookCount: 3` → 3; `image: null` → null.
- [ ] Testi çalıştır, FAIL (dosya yok).
- [ ] Model, data source (status != 200 → Exception), repository, impl, DI.
- [ ] `flutter test test/author_model_test.dart` PASS.

### Task 2: HomeCubit yazarları yükler

**Files:**
- Modify: `lib/features/home/presentation/cubit/home/home_cubit.dart`, `home_state.dart`, `lib/app/di.dart:448`
- Modify: `test/home_cubit_test.dart`, `test/language_reload_test.dart` (ctor)

**Interfaces — Consumes:** `AuthorRepository.getAuthors()`. **Produces:** `HomeCubit({required HomeRepository homeRepository, required AuthorRepository authorRepository})`, `HomeLoaded.authors: List<AuthorModel>`.

- [ ] Testler: `_FakeAuthorRepository(fail)`; "Yazarlar yüklenir" → `state.authors` uzunluk 1; "Yazar isteği başarısızsa diğer bölümler yine gösterilir" → `authors` boş, `booksByLang` uzunluk 1. "Tüm istekler başarısız" testinde yazar repo da başarısız.
- [ ] FAIL.
- [ ] Cubit + state + DI; yazar sonucu `results` listesine girer.
- [ ] `flutter test` (tüm suite) PASS.

### Task 3: UI — AuthorItem, bölüm, l10n

**Files:**
- Create: `lib/features/author/presentation/widget/author_item.dart` — `AuthorItem({required AuthorModel author})`
- Modify: `lib/features/home/presentation/widget/custom_home_category.dart` (`final VoidCallback? onTap`, StatelessWidget alanları final)
- Modify: `lib/features/home/presentation/page/home_page.dart` (newBooks bölümünün altına `_buildAuthorSection`)
- Modify: `lib/localization/l10n/app_{tr,en,ru}.arb` + `flutter gen-l10n`

- [ ] AuthorItem: `CircleAvatar` benzeri yuvarlak `CachedNetworkImage` (boş/null/hata → `Icons.person`), ad `maxLines: 2` ellipsis ortalı, `bookCount` satırı koşullu.
- [ ] Bölüm: `CustomHomeCategory(title: l10n.authors)` + yatay `ListView.builder`.
- [ ] `flutter analyze` temiz (yeni uyarı yok), `flutter test` PASS.

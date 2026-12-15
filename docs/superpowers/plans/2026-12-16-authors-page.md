# Yazarlar Sayfası — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ana sayfa Yazarlar okundan açılan, 20'şer yüklenen, iki sütunlu yazarlar sayfası.
**Architecture:** `AuthorRepository.getAuthors({int page = 1, int limit = 10})`; yeni `AuthorsCubit` (sayfalama) + `AuthorsPage` (auto_route).
**Tech Stack:** Flutter, flutter_bloc, auto_route (+ build_runner), get_it, flutter_test.
**Spec:** `docs/superpowers/specs/2026-12-16-authors-page-design.md`

## Global Constraints
- Sayfa boyutu 20; `hasMore = fetched.length >= 20`.
- Kartlar tıklanmaz; arama yok.

## Review Focus
- Hızlı ardışık kaydırma → aynı sayfa iki kez istenmez (cubit içi guard, test).
- Sonraki sayfa hatası → liste korunur, hasMore true kalır (test).
- Ekranı doldurmayan ilk sayfa (büyük ekran) → kaydırma olmadan da sonraki sayfa yüklenebilmeli (scroll listener + post-frame kontrol).
- Sayfadan çıkınca cubit kapanır (BlocProvider create).
- Dil değişimi: sayfa açıkken değil, yeniden açınca yeni dilde (kabul).

---

### Task 1: Repository sayfa parametresi + AuthorsCubit
**Files:** Modify `lib/features/author/{domain/repository/author_repository.dart,data/repository/author_repository_impl.dart,data/data_source/author_data_source.dart}`; Create `lib/features/author/presentation/cubit/authors_cubit.dart`, `authors_state.dart`; Modify `lib/app/di.dart`, `test/home_cubit_test.dart`, `test/language_reload_test.dart` (fake imza); Test `test/authors_cubit_test.dart`.
**Produces:** `AuthorsCubit({required AuthorRepository authorRepository})`, `Future<void> fetchAuthors()`, `Future<void> loadMore()`, `static const pageSize = 20`; states `AuthorsInitial`, `AuthorsLoading`, `AuthorsLoaded(authors, hasMore, isLoadingMore)`, `AuthorsError`.
- [ ] Testler: ilk sayfa 20 → Loaded(20, hasMore true), istek page 1 limit 20; loadMore → 40, page 2; ikinci sayfa 5 → hasMore false, üçüncü loadMore istek atmaz; eşzamanlı iki loadMore → tek istek; loadMore hatası → 20 yazar korunur, hasMore true, isLoadingMore false; ilk istek hatası → AuthorsError.
- [ ] FAIL → uygula → `flutter test` PASS → commit.

### Task 2: AuthorsPage + route + ana sayfa bağlantısı + AuthorItem avatarSize
**Files:** Create `lib/features/author/presentation/page/authors_page.dart` (`@RoutePage()`); Modify `lib/app/router/app_router.dart`, `app_router.gr.dart` (build_runner), `author_item.dart`, `home_page.dart`; Test `test/author_item_test.dart` (avatarSize).
- [ ] Test: `AuthorItem(avatarSize: 100)` → avatar 100x100.
- [ ] FAIL → uygula; `dart run build_runner build --delete-conflicting-outputs`; `flutter analyze` yeni sorun yok; `flutter test` PASS → commit.

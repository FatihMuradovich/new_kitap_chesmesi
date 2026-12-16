# Yazar Detay Sayfası — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Yazar kartından açılan detay sayfası: foto, açıklama (devamını oku), 2 sütun kitaplar.
**Architecture:** `AuthorModel.desc`; `AuthorDetailPage(author)` (auto_route) + mevcut `BookByAuthorIdCubit`; `AuthorItem.onTap`.
**Tech Stack:** Flutter, flutter_bloc, auto_route, readmore, get_it, flutter_test.
**Spec:** `docs/superpowers/specs/2026-12-16-author-detail-design.md`

## Global Constraints
- Kitap isteği `authorIds` + `limit: 100`. Yalnızca `Available` kitaplar.
- l10n: `authorBooks` tr "Awtoryň kitaplary" / en "Books by author" / ru "Книги автора";
  `authorHasNoBooks` tr "Bu awtoryň häzirlikçe kitaby ýok" / en "This author has no books yet" / ru "У этого автора пока нет книг".

## Review Focus
- `desc` null/boş/yalnız boşluk → hakkında bölümü yok (test).
- Hiç Available kitap yok → boş mesajı (test).
- Kitap isteği hatası → yalnız kitaplar bölümünde tekrar dene; foto/ad görünür (test).
- Uzun açıklama → ReadMoreText kısaltır.
- Kitap detayından geri dönme / iç içe yazar → yazar sayfası kendi cubit'ini kapatır.

---

### Task 1: Model desc + kitap limiti
**Files:** Modify `author_model.dart`, `test/author_model_test.dart`, `lib/features/book/data/data_source/book_by_author_data_source.dart` (`'limit': 100`).
- [ ] Test: `fromMap` `desc` okur; yoksa null. FAIL → uygula → PASS → commit.

### Task 2: AuthorDetailPage + onTap bağlantıları
**Files:** Create `lib/features/author/presentation/page/author_detail_page.dart`; Modify `author_item.dart` (`VoidCallback? onTap`), `authors_page.dart`, `home_page.dart`, `app_router.dart` (+ build_runner), arb ×3 (+ gen-l10n); Test `test/author_detail_page_test.dart`, `test/author_item_test.dart`.
**Interfaces:** `AuthorDetailPage({required AuthorModel author})`; kartlar `di<AppRouter>().push(AuthorDetailRoute(author: a))`.
- [ ] Testler: AuthorItem onTap çağrılır; detay: desc varsa metin görünür, boşsa görünmez; sadece Available kitap kartları; kitap yoksa `authorHasNoBooks`; hata → ErrorRetryView ve yazar adı görünür.
- [ ] FAIL → uygula → `flutter test` + `flutter analyze` → commit.

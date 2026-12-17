# Yazar Detay Yeniden Tasarım — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Yazar detayının üst kısmını Claude Design "Awtor sahypasy"na benzetmek.
**Architecture:** `AuthorBookStats.from(books)` (saf); `AuthorAvatar(showInitialsOf:)`; `author_detail_page.dart` başlık/degrade/istatistik/hakkında yeniden.
**Spec:** `docs/superpowers/specs/2026-12-17-author-detail-redesign-design.md`

## Review Focus
- Puanı olmayan kitaplar ortalamaya girmez; hepsi 0 → puan hücresi yok (birim test).
- Satışta olmayan kitap sayıya/ortalamaya girmez (birim test).
- Kısa açıklamada "Doly oka" yok; uzunda var ve açılıp kapanır (widget test).
- Tek kelimelik / boşluklu ad → baş harfler doğru (birim test).
- Büyük yazı ölçeğinde başlık/istatistik taşmaz.

### Task 1: AuthorBookStats + baş harfler
**Files:** Create `lib/features/author/domain/model/author_book_stats.dart` (`AuthorBookStats{int count; double? averageRating}`, `factory from(List<BookModel>)`), Modify `author_avatar.dart` (`String? initialsOf`, top-level `String authorInitials(String name)`); Test `test/author_book_stats_test.dart`, `test/author_avatar_test.dart`.
- [ ] Testler → FAIL → uygula → PASS → commit.

### Task 2: Sayfa üst kısmı
**Files:** Modify `author_detail_page.dart`, arb ×3 + gen-l10n; Test `test/author_detail_page_test.dart`.
- [ ] Testler: başlık "Author"; foto yoksa baş harfler; uzun desc → "Read more", dokununca "Show less"; kısa desc → toggle yok; boş desc → yok. FAIL → uygula → `flutter test` + analyze → commit.

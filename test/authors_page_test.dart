import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/app/di.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/domain/repository/author_repository.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/cubit/authors_cubit.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/page/authors_page.dart';
import 'package:new_kitap_chesmesi/localization/l10n/app_localizations.dart';

/// 1. sayfa dolu gelir, sonraki sayfalar ağ gecikmesinden sonra hata verir.
class _OfflineAfterFirstPage implements AuthorRepository {
  final List<int> requestedPages = [];

  @override
  Future<List<AuthorModel>> getAuthors({int page = 1, int limit = 10}) async {
    requestedPages.add(page);
    if (page == 1) {
      return List.generate(
        limit,
        (i) => AuthorModel(id: i + 1, name: 'Yazar ${i + 1}'),
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
    throw Exception('offline');
  }
}

void main() {
  late _OfflineAfterFirstPage repo;

  setUp(() {
    repo = _OfflineAfterFirstPage();
    di.registerFactory(() => AuthorsCubit(authorRepository: repo));
  });

  tearDown(() => di.unregister<AuthorsCubit>());

  testWidgets(
      'Sonraki sayfa hata verince kullanıcı kaydırmadan yeniden istek atılmaz',
      (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AuthorsPage(),
        ),
      ),
    );
    await tester.pump();

    final position =
        tester.state<ScrollableState>(find.byType(Scrollable)).position;
    position.jumpTo(position.maxScrollExtent);

    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(repo.requestedPages, [1, 2]);
  });
}

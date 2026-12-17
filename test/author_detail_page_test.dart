import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/app/di.dart';
import 'package:new_kitap_chesmesi/common/widgets/error_retry_view.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/page/author_detail_page.dart';
import 'package:new_kitap_chesmesi/features/book/domain/model/book_model.dart';
import 'package:new_kitap_chesmesi/features/book/domain/repository/book_by_author_repository.dart';
import 'package:new_kitap_chesmesi/features/book/presentation/cubit/getBookByAuthorId/book_by_author_id_cubit.dart';
import 'package:new_kitap_chesmesi/localization/l10n/app_localizations.dart';

BookModel _book(int id, String status) => BookModel(
      id: id,
      name: 'Kitap $id',
      price: '10',
      status: status,
      createdAt: null,
      stock: 1,
      images: const [],
    );

class _FakeBookByAuthorRepository implements BookByAuthorRepository {
  _FakeBookByAuthorRepository({this.books = const [], this.fail = false});

  final List<BookModel> books;
  final bool fail;

  @override
  Future<List<BookModel>> fetchBookByAuthorId(int authorId) async {
    if (fail) throw Exception('offline');
    return books;
  }
}

void main() {
  void useRepository(_FakeBookByAuthorRepository repo) {
    di.registerFactory(() => BookByAuthorIdCubit(bookByAuthorRepository: repo));
  }

  tearDown(() => di.unregister<BookByAuthorIdCubit>());

  Future<void> pumpPage(WidgetTester tester, AuthorModel author) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AuthorDetailPage(author: author),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('Açıklaması olan yazarın hakkında yazısı gösterilir',
      (tester) async {
    useRepository(_FakeBookByAuthorRepository());

    await pumpPage(
      tester,
      const AuthorModel(id: 1, name: 'Thomas Erikson', desc: 'Swedish author'),
    );

    expect(find.textContaining('Swedish author'), findsOneWidget);
  });

  testWidgets('Açıklaması boş yazarda hakkında bölümü gösterilmez',
      (tester) async {
    useRepository(_FakeBookByAuthorRepository());

    await pumpPage(tester, const AuthorModel(id: 1, name: 'A', desc: '  '));

    expect(find.text('Read more'), findsNothing);
  });

  testWidgets('Satışta kitabı olmayan yazarda boş mesajı gösterilir',
      (tester) async {
    useRepository(_FakeBookByAuthorRepository(
      books: [_book(1, 'OutOfStock'), _book(2, 'Unavailable')],
    ));

    await pumpPage(tester, const AuthorModel(id: 1, name: 'A'));

    expect(find.text('This author has no books yet'), findsOneWidget);
  });

  testWidgets('Kitaplar yüklenemezse yazar yine görünür, tekrar dene çıkar',
      (tester) async {
    useRepository(_FakeBookByAuthorRepository(fail: true));

    await pumpPage(tester, const AuthorModel(id: 1, name: 'Carmine Gallo'));

    expect(find.text('Carmine Gallo'), findsWidgets);
    expect(find.byType(ErrorRetryView), findsOneWidget);
  });

  testWidgets('Başlıkta "Author" yazar, fotoğrafı olmayan yazarda baş harfler',
      (tester) async {
    useRepository(_FakeBookByAuthorRepository());

    await pumpPage(tester, const AuthorModel(id: 1, name: 'Maral Atmaca'));

    expect(find.widgetWithText(AppBar, 'Author'), findsOneWidget);
    expect(find.text('MA'), findsOneWidget);
  });

  testWidgets('Kısa açıklamada "devamını oku" çıkmaz', (tester) async {
    useRepository(_FakeBookByAuthorRepository());

    await pumpPage(
      tester,
      const AuthorModel(id: 1, name: 'A', desc: 'Swedish author'),
    );

    expect(find.text('Read more'), findsNothing);
  });

  testWidgets('Uzun açıklama kısaltılır, dokununca açılıp kapanır',
      (tester) async {
    useRepository(_FakeBookByAuthorRepository());

    await pumpPage(
      tester,
      AuthorModel(id: 1, name: 'A', desc: List.filled(200, 'word').join(' ')),
    );

    await tester.tap(find.text('Read more'));
    await tester.pump();
    expect(find.text('Show less'), findsOneWidget);

    await tester.ensureVisible(find.text('Show less'));
    await tester.pump();
    await tester.tap(find.text('Show less'));
    await tester.pump();
    expect(find.text('Read more'), findsOneWidget);
  });

  testWidgets('Uygulama teması ikonları siyah yapsa da geri oku beyazdır',
      (tester) async {
    useRepository(_FakeBookByAuthorRepository());
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          theme: ThemeData(
            appBarTheme: const AppBarTheme(
              iconTheme: IconThemeData(color: Colors.black),
            ),
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AuthorDetailPage(
                      author: AuthorModel(id: 1, name: 'A')),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final iconColor =
        IconTheme.of(tester.element(find.byType(BackButtonIcon))).color;
    expect(iconColor, Colors.white);
  });

  testWidgets('Adı boş gelen yazarda sayfa çökmez', (tester) async {
    useRepository(_FakeBookByAuthorRepository());

    await pumpPage(tester, const AuthorModel(id: 1, name: ''));

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });

  testWidgets('Temanın harf aralığıyla taşan açıklamada "devamını oku" çıkar',
      (tester) async {
    useRepository(_FakeBookByAuthorRepository());
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(
            textTheme: const TextTheme(
              bodyMedium: TextStyle(letterSpacing: 10),
            ),
          ),
          home: AuthorDetailPage(
            author: AuthorModel(
              id: 1,
              name: 'A',
              // Harf aralığı olmadan 3 satıra sığar, 10px aralıkla taşar.
              desc: List.filled(12, 'aaaa').join(' '),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Read more'), findsOneWidget);
  });
}

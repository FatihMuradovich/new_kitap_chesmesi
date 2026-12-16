import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/widget/author_item.dart';
import 'package:new_kitap_chesmesi/localization/l10n/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester,
  AuthorModel author, {
  double? avatarSize,
}) {
  return tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: avatarSize == null
              ? AuthorItem(author: author)
              : AuthorItem(author: author, avatarSize: avatarSize),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Fotoğrafı olmayan yazar için kişi ikonu ve adı gösterilir',
      (tester) async {
    await _pump(tester, const AuthorModel(id: 1, name: 'Thomas Erikson'));

    expect(find.text('Thomas Erikson'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);
  });

  testWidgets('Kitap sayısı yalnızca API gönderirse gösterilir',
      (tester) async {
    await _pump(tester, const AuthorModel(id: 1, name: 'A'));
    expect(find.text('3 books'), findsNothing);

    await _pump(tester, const AuthorModel(id: 1, name: 'A', bookCount: 3));
    expect(find.text('3 books'), findsOneWidget);
  });

  testWidgets('Büyük sistem yazısında uzun ad ve kitap sayısı kartı taşırmaz',
      (tester) async {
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
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Center(
              child: SizedBox(
                width: 100,
                height: 150,
                child: AuthorItem(
                  author: const AuthorModel(
                    id: 1,
                    name: 'Gabriel García Márquez Gabriel García Márquez',
                    bookCount: 12,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('12 books'), findsOneWidget);
  });

  testWidgets('Izgarada fotoğraf istenen boyutta çizilir', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(tester, const AuthorModel(id: 1, name: 'A'), avatarSize: 100);

    final avatar = find.ancestor(
      of: find.byIcon(Icons.person),
      matching: find.byType(Container),
    );
    expect(tester.getSize(avatar.first), const Size(100, 100));
  });

  testWidgets('Karta basınca onTap çağrılır', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, __) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: AuthorItem(
              author: const AuthorModel(id: 1, name: 'Thomas Erikson'),
              onTap: () => tapped = true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Thomas Erikson'));

    expect(tapped, isTrue);
  });
}

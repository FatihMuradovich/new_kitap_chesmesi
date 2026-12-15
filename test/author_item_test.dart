import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/widget/author_item.dart';
import 'package:new_kitap_chesmesi/localization/l10n/app_localizations.dart';

Future<void> _pump(WidgetTester tester, AuthorModel author) {
  return tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: AuthorItem(author: author)),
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
}

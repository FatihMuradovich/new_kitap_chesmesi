import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/order/domain/model/order_model.dart';
import 'package:new_kitap_chesmesi/features/order/presentation/widget/order_status_ui.dart';
import 'package:new_kitap_chesmesi/localization/l10n/app_localizations.dart';

Future<void> pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 640),
      builder: (_, __) => MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  testWidgets('shipped: ilk üç adım tikli, dördüncü değil', (tester) async {
    await pump(
        tester, const OrderStepperHorizontal(status: OrderStatus.shipped));
    expect(find.byIcon(Icons.check), findsNWidgets(3));
  });

  testWidgets('delivered: dört adım tikli', (tester) async {
    await pump(
        tester, const OrderStepperHorizontal(status: OrderStatus.delivered));
    expect(find.byIcon(Icons.check), findsNWidgets(4));
  });

  testWidgets('320 px genişlikte taşma yok ve 4 etiket görünür',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pump(
        tester, const OrderStepperHorizontal(status: OrderStatus.confirmed));

    expect(tester.takeException(), isNull);
    expect(find.text('Garaşylýar'), findsOneWidget);
    expect(find.text('Tassyklandy'), findsOneWidget);
    expect(find.text('Ýolda'), findsOneWidget);
    expect(find.text('Gowşuryldy'), findsOneWidget);
  });
}

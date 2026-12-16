import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/book/domain/model/book_model.dart';
import 'package:new_kitap_chesmesi/features/order/domain/model/order_model.dart';
import 'package:new_kitap_chesmesi/features/order/presentation/page/order_detail_page.dart';
import 'package:new_kitap_chesmesi/features/order/presentation/widget/order_status_ui.dart';
import 'package:new_kitap_chesmesi/localization/l10n/app_localizations.dart';

Future<void> pump(WidgetTester tester, Widget child, {double textScale = 1}) {
  return tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 640),
      builder: (_, __) => MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
}

OrderData _order() => OrderData(
      id: 1052,
      total: '620.00',
      status: OrderStatus.pending,
      address: 'Mary, Baýramaly',
      createdAt: '2026-11-20T14:32:00Z',
      updatedAt: '2026-11-20T14:32:00Z',
      orderItems: const [],
    );

OrderItemData _item({
  required String name,
  required String author,
  required int qty,
  required String price,
}) =>
    OrderItemData(
      id: 1,
      bookId: 5,
      quantity: qty,
      price: price,
      book: BookModel(
        id: 5,
        name: name,
        price: price,
        status: 'Active',
        createdAt: null,
        stock: 10,
        images: [],
        author: Author(id: 1, name: author),
      ),
    );

void main() {
  testWidgets('özet kartında stepper yok, toplam ve tarih-saat var',
      (tester) async {
    await pump(tester, OrderSummaryCard(order: _order()));
    expect(find.byType(OrderStepperHorizontal), findsNothing);
    expect(find.text('620.00 m.'), findsOneWidget);
    expect(find.text('#1052'), findsOneWidget);
    expect(find.textContaining('20.11.2026'), findsOneWidget);
  });

  testWidgets('kitaplar kartı: adet × fiyat ve satır toplamı, yazar yok',
      (tester) async {
    await pump(
      tester,
      OrderItemsCard(items: [
        _item(
            name: 'Halallyk kyssalar',
            author: 'Yazar X',
            qty: 2,
            price: '130.00'),
      ]),
    );
    expect(find.text('2 × 130.00 m.'), findsOneWidget);
    expect(find.text('260.00 m.'), findsOneWidget);
    expect(find.text('Yazar X'), findsNothing);
  });

  testWidgets('kitabı olmayan kalem #bookId ve ikonla çizilir', (tester) async {
    await pump(
      tester,
      OrderItemsCard(items: [
        OrderItemData(id: 1, bookId: 77, quantity: 1, price: '60.00'),
      ]),
    );
    expect(find.text('#77'), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
  });

  testWidgets('uzun adlı kitap 1.3 ölçekte taşmaz', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final longItem = _item(
      name: 'Çok uzun bir kitap adı ' * 4,
      author: 'Yazar X',
      qty: 12,
      price: '1130.00',
    );
    await pump(tester, OrderItemsCard(items: [longItem]), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });
}

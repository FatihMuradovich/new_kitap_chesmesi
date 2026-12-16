import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/order/domain/model/order_model.dart';
import 'package:new_kitap_chesmesi/features/order/presentation/page/my_orders_page.dart';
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

OrderItemData _item(int id) =>
    OrderItemData(id: id, bookId: id, quantity: 1, price: '100.00');

OrderData _order({List<OrderItemData>? items}) => OrderData(
      id: 1052,
      total: '620.00',
      status: OrderStatus.shipped,
      address: 'Mary, Baýramaly',
      createdAt: '2026-11-12T10:00:00Z',
      updatedAt: '2026-11-12T10:00:00Z',
      orderItems: items ?? [_item(1), _item(2), _item(3)],
    );

void main() {
  testWidgets('geçmiş kartında adres görünmez, tarih ve toplam görünür',
      (tester) async {
    await pump(
      tester,
      OrderHistoryCard(order: _order().withStatus(OrderStatus.delivered)),
    );
    expect(find.text('Mary, Baýramaly'), findsNothing);
    expect(find.text('12.11.2026'), findsOneWidget);
    expect(find.text('620.00 m.'), findsOneWidget);
  });

  testWidgets('geçmiş kartında kalem sayısı boş listede de görünür',
      (tester) async {
    await pump(
      tester,
      OrderHistoryCard(
        order: _order(items: []).withStatus(OrderStatus.delivered),
      ),
    );
    expect(find.text('0 sany kitap'), findsOneWidget);
    expect(find.byType(OrderStatusChip), findsOneWidget);
  });

  testWidgets('aktif kartta durum çipi ve yatay gösterge var, tarih yok',
      (tester) async {
    await pump(tester, ActiveOrderCard(order: _order()));
    expect(find.byType(OrderStatusChip), findsOneWidget);
    expect(find.byType(OrderStepperHorizontal), findsOneWidget);
    expect(find.text('12.11.2026'), findsNothing);
    expect(find.text('Mary, Baýramaly'), findsNothing);
    expect(find.byIcon(Icons.location_on_outlined), findsNothing);
  });

  testWidgets('aktif kart büyük yazıda taşmaz', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pump(tester, ActiveOrderCard(order: _order()), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('geçmiş kartı büyük yazıda taşmaz', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pump(
      tester,
      OrderHistoryCard(order: _order().withStatus(OrderStatus.confirmed)),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });
}

# Sargyt barada Sayfası Yeniden Tasarım — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `OrderDetailPage`'i canvas'taki SargytMaglumaty artboard'una eşitlemek; Sargytlarym aktif kartından adresi kaldırmak.

**Architecture:** `order_detail_page.dart` içindeki özel kart widget'ları yerinde yeniden düzenlenir ve test için public yapılır. Dikey `OrderStepper`/`StatusStepRow` silinir. İptal butonu `Scaffold.bottomNavigationBar`'a taşınır. Cubit/veri katmanı değişmez.

**Tech Stack:** Flutter, flutter_screenutil, flutter_bloc, cached_network_image, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-17-order-detail-redesign-design.md`

## Global Constraints

- Ölçüler: canvas px ÷ 1.222 → `.w/.h/.sp` (ScreenUtil 360×640).
- Font `fontFamily: 'Poppins-regular'`; vurgu `CustomColors.orangeColor`; durum renkleri `orderStatusColor`/`OrderStatusChip`.
- Detay kartları: beyaz, radius 13, padding 13.w, **gölgesiz**, kartlar arası 10.h.
- Adres ve sipariş notu yalnızca detay sayfasında.
- Birim fiyat `item.price` (dondurulmuş) — `book.price` asla.
- Metinler l10n'dan (`orderTotal`, `orderItems`, `deliveryAddress`, `note`, `orderStatusHistoryTitle`, `cancelOrder`, `orderActor*`); yeni arb anahtarı yok.
- İptal diyaloğu (`_CancelOrderDialog`), `_confirmCancel`, `_DetailError`, yükleme/hata durumları değişmez.
- Yalnızca dokunulan dosyalar açık yolla stage edilir.

## Review Focus

- Uzun kitap adı + 1.3 yazı ölçeği → kitap satırı taşmamalı, ad tek satır ellipsis (Task 1 testi).
- Görseli olmayan / `book == null` kalem → ikonlu yer tutucu ve `#bookId` adı, çökme yok (Task 1 testi).
- `desc` null veya boş → "Bellik" satırı görünmemeli (Task 2 testi).
- İptal edilemeyen sipariş (delivered/cancelled/shipped) → alt buton hiç görünmemeli (Task 2 testi).
- Uzun iptal notu ve uzun aktör/tarih satırı 1.3 ölçekte durum kartını taşırmamalı (Task 2 testi).

---

### Task 1: Özet kartı ve kitaplar kartı

**Files:**
- Modify: `lib/features/order/presentation/page/order_detail_page.dart`
- Test: `test/order_detail_cards_test.dart` (yeni)

**Interfaces:**
- Produces: `class OrderSummaryCard extends StatelessWidget { const OrderSummaryCard({super.key, required this.order}); final OrderData order; }`, `class OrderItemsCard extends StatelessWidget { const OrderItemsCard({super.key, required this.items}); final List<OrderItemData> items; }`, ve kart kabuğu `_CardShell` (gölgesiz, radius 13, padding 13.w — Task 2 de kullanır).

Değişiklikler (spec):
- AppBar başlığı: `fontWeight` kaldır, 16.sp.
- `_SummaryCard` → `OrderSummaryCard`: satır `#id` (16.sp bold siyah) + `OrderStatusChip`; 4.h; `formatOrderDateTime` (11.sp `grey[500]`); 8.h; "Jemi" (14.sp `grey[700]`) ↔ toplam (14.sp bold turuncu). Stepper, iptal şeridi ve Divider kaldırılır.
- `_OrderItemTile` + dış başlık → `OrderItemsCard`: tek `_CardShell`; içinde başlık `l10n.orderItems` (14.sp bold), 10.h; her kalem satırı: kapak 39.w×52.w (`ClipRRect` radius 5, `grey[100]` zemin, `BoxFit.contain`; görsel yoksa ortalı `Icons.menu_book_outlined` 20.sp `grey[400]`), 10.w, `Expanded` sütun: ad (12.sp, maxLines 1, ellipsis; `book?.name ?? '#${item.bookId}'`) ve `'${item.quantity} × ${item.price} m.'` (11.sp `grey[600]`), 8.w, sağda `'${item.lineTotal.toStringAsFixed(2)} m.'` (12.sp bold). Satırlar arası 8.h. Yazar ve "xN" kaldırılır.
- Sayfa gövdesi: `OrderSummaryCard`, 10.h, (kalem varsa) `OrderItemsCard`, 10.h, sonra mevcut teslimat/durum bölümleri (Task 2 değiştirecek).
- `_CardShell`: gölge kaldır, radius 13, padding 13.w.

- [ ] **Step 1: Failing test yaz.** Sarmalayıcı `test/my_orders_cards_test.dart`'taki `pump` ile aynı (ScreenUtil 360×640, `Locale('tr')`, `textScale` parametresi, `Scaffold(body: SingleChildScrollView(child: …))`). Kalemler için `OrderItemData`, kitap için `BookModel` — kurucu alanlarını `lib/features/book/domain/model/book_model.dart`'tan oku (yazar zorunlu olabilir).

```dart
testWidgets('özet kartında stepper yok, toplam ve tarih-saat var', (tester) async {
  await pump(tester, OrderSummaryCard(order: order)); // id 1052, pending, total '620.00', createdAt '2026-11-20T14:32:00Z'
  expect(find.byType(OrderStepperHorizontal), findsNothing);
  expect(find.text('620.00 m.'), findsOneWidget);
  expect(find.text('#1052'), findsOneWidget);
  expect(find.textContaining('20.11.2026'), findsOneWidget);
});
testWidgets('kitaplar kartı: adet × fiyat ve satır toplamı, yazar yok', (tester) async {
  await pump(tester, OrderItemsCard(items: [item(name: 'Halallyk kyssalar', author: 'Yazar X', qty: 2, price: '130.00')]));
  expect(find.text('2 × 130.00 m.'), findsOneWidget);
  expect(find.text('260.00 m.'), findsOneWidget);
  expect(find.text('Yazar X'), findsNothing);
});
testWidgets('kitabı olmayan kalem #bookId ve ikonla çizilir', (tester) async {
  await pump(tester, OrderItemsCard(items: [OrderItemData(id: 1, bookId: 77, quantity: 1, price: '60.00')]));
  expect(find.text('#77'), findsOneWidget);
  expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
});
testWidgets('uzun adlı kitap 1.3 ölçekte taşmaz', (tester) async {
  // view 360×640, dpr 1, addTearDown(tester.view.reset); ad 80 karakter
  await pump(tester, OrderItemsCard(items: [longItem]), textScale: 1.3);
  expect(tester.takeException(), isNull);
});
```

- [ ] **Step 2:** `flutter test test/order_detail_cards_test.dart` → FAIL (`OrderSummaryCard` tanımsız).
- [ ] **Step 3:** Değişiklikleri uygula.
- [ ] **Step 4:** Aynı komut → PASS; `flutter test` tamamı → PASS.
- [ ] **Step 5: Commit**

```bash
git add lib/features/order/presentation/page/order_detail_page.dart test/order_detail_cards_test.dart
git commit -m "Sargyt barada: özet ve kitaplar kartı tasarıma göre yenilendi"
```

### Task 2: Adres, durum kartı, sabit iptal butonu, dikey stepper temizliği

**Files:**
- Modify: `lib/features/order/presentation/page/order_detail_page.dart`
- Modify: `lib/features/order/presentation/widget/order_status_ui.dart` (OrderStepper + StatusStepRow sil)
- Test: `test/order_detail_cards_test.dart`

**Interfaces:**
- Consumes: `_CardShell`, `OrderSummaryCard`, `OrderItemsCard` (Task 1).
- Produces: `class OrderDeliveryCard extends StatelessWidget { const OrderDeliveryCard({super.key, required this.order}); }`, `class OrderStatusHistoryCard extends StatelessWidget { const OrderStatusHistoryCard({super.key, required this.history}); final List<OrderStatusHistory> history; }`, `class OrderCancelBar extends StatelessWidget { const OrderCancelBar({super.key, required this.isCancelling, required this.onCancel}); final bool isCancelling; final VoidCallback onCancel; }`.

Değişiklikler (spec):
- `_DeliveryCard` → `OrderDeliveryCard`: konum ikonu 18.sp `grey[500]`, 8.w, sütun: `l10n.deliveryAddress` (12.sp w600 siyah), 2.h, adres (12.sp `grey[700]`, boşsa '-'). `desc` dolu ise 10.h sonra aynı düzende `Icons.sticky_note_2_outlined` + `l10n.note` + metin.
- `_StatusTimeline` + dış başlık → `OrderStatusHistoryCard`: tek `_CardShell`; başlık `l10n.orderStatusHistoryTitle` (14.sp bold), 10.h; her kayıt: sol sütunda 10.w renkli nokta (`orderStatusColor`, üstten 4.h) ve son değilse 2 px `grey[300]` çizgi; 10.w; sütun: durum adı (12.sp w600 siyah), `'${orderActorLabel(context, e.actorType)} · ${formatOrderDateTime(e.createdAt)}'` (11.sp `grey[500]`), not varsa 4.h + italik 11.sp `grey[700]`. Kayıtlar arası 12.h. Boş liste → kart çizilmez (sayfada `if`).
- `OrderCancelBar`: `SafeArea(top: false)` içinde `Padding(EdgeInsets.fromLTRB(13.w, 8.h, 13.w, 13.h))`, `SizedBox(width: double.infinity, height: 43.h)`, mevcut `CustomButton` (backgroundColor `Colors.red`; radius 10 zaten içinde; `onTap: null` verildiğinde no-op'a düşer — gövdedeki eski butonla aynı davranış), içerik: `isCancelling` ise 20.w beyaz `CircularProgressIndicator(strokeWidth: 2)`, değilse `l10n.cancelOrder` beyaz bold 14.sp; `isCancelling` iken `onTap: null`.
- Sayfa: `Scaffold.bottomNavigationBar` → yalnızca yüklü sipariş `canCancel` iken `OrderCancelBar` (BlocBuilder ile; diğer durumlarda null). Gövdedeki eski buton ve en alttaki 24.h boşluk kaldırılır (gövde sonuna 16.h kalsın).
- `order_status_ui.dart`: `OrderStepper` ve `StatusStepRow` sınıflarını ve doc yorumlarını sil.

- [ ] **Step 1: Failing test yaz** (aynı dosyaya).

```dart
testWidgets('not yalnızca doluyken görünür', (tester) async {
  await pump(tester, OrderDeliveryCard(order: orderWith(desc: null)));
  expect(find.text('Bellik'), findsNothing);
  expect(find.text('Mary, Baýramaly'), findsOneWidget);
  await pump(tester, OrderDeliveryCard(order: orderWith(desc: 'Gapyda goýuň')));
  expect(find.text('Bellik'), findsOneWidget);
  expect(find.text('Gapyda goýuň'), findsOneWidget);
});
testWidgets('durum kartı: başlık içeride, "Siz · tarih" satırı', (tester) async {
  await pump(tester, OrderStatusHistoryCard(history: [OrderStatusHistory(id: 1, status: OrderStatus.pending, actorType: 'User', createdAt: '2026-11-20T14:32:00Z')]));
  expect(find.text('Sargydyň ýagdaýy'), findsOneWidget);
  expect(find.textContaining('Siz · 20.11.2026'), findsOneWidget);
});
testWidgets('uzun iptal notu 1.3 ölçekte taşmaz', (tester) async {
  // view 360×640, dpr 1; note 200 karakter, actorType 'Admin'
  await pump(tester, OrderStatusHistoryCard(history: [cancelledEntryWithLongNote]), textScale: 1.3);
  expect(tester.takeException(), isNull);
});
testWidgets('iptal çubuğu: yüklenirken metin yok ve dokunulamaz', (tester) async {
  var taps = 0;
  await pump(tester, OrderCancelBar(isCancelling: false, onCancel: () => taps++));
  await tester.tap(find.text('Sargydy ýatyr'));
  expect(taps, 1);
  await pump(tester, OrderCancelBar(isCancelling: true, onCancel: () => taps++));
  expect(find.text('Sargydy ýatyr'), findsNothing);
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
});
```

İptal edilemeyen siparişte butonun görünmemesi `canCancel` koşuluyla sayfa seviyesinde; sayfa DI gerektirdiği için widget testi yok — reviewer kodda `canCancel` kontrolünü doğrular.

- [ ] **Step 2:** `flutter test test/order_detail_cards_test.dart` → FAIL (`OrderDeliveryCard` tanımsız).
- [ ] **Step 3:** Değişiklikleri uygula.
- [ ] **Step 4:** `flutter test` tamamı → PASS; `flutter analyze lib/features/order test` → yalnızca önceden var olan 2 `file_names` info.
- [ ] **Step 5: Commit**

```bash
git add lib/features/order/presentation/page/order_detail_page.dart lib/features/order/presentation/widget/order_status_ui.dart test/order_detail_cards_test.dart
git commit -m "Sargyt barada: adres, durum kartı ve sabit iptal butonu; dikey stepper kaldırıldı"
```

### Task 3: Sargytlarym aktif kartından adres kaldırma

**Files:**
- Modify: `lib/features/order/presentation/page/my_orders_page.dart` (`ActiveOrderCard`)
- Test: `test/my_orders_cards_test.dart`

- [ ] **Step 1:** `my_orders_cards_test.dart`'taki "aktif kartta durum çipi ve yatay gösterge var, tarih yok" testindeki `expect(find.text('Mary, Baýramaly'), findsOneWidget)` → `findsNothing` yap ve `expect(find.byIcon(Icons.location_on_outlined), findsNothing)` ekle.
- [ ] **Step 2:** `flutter test test/my_orders_cards_test.dart` → FAIL.
- [ ] **Step 3:** `ActiveOrderCard`'da adres `Row`'unu ve ondan sonraki 10.h boşluğu sil; Divider'dan sonra 10.h ve doğrudan "N sany kitap" ↔ toplam satırı.
- [ ] **Step 4:** `flutter test` → PASS.
- [ ] **Step 5: Commit**

```bash
git add lib/features/order/presentation/page/my_orders_page.dart test/my_orders_cards_test.dart
git commit -m "Sargytlarym: aktif karttan adres kaldırıldı (adres yalnızca detayda)"
```

### Task 4: Görsel kontrol (controller)

- [ ] Geçici bir golden testle (commit edilmez) gerçek Poppins + MaterialIcons fontlarıyla detay sayfası düzeni (özet, kitaplar, adres+not, durum, alttaki buton) ve Sargytlarym 440×956 olarak çizilir, canvas'la karşılaştırılır; fark varsa ilgili task'a dönülür. Disk yer verirse simülatörde de bakılır.

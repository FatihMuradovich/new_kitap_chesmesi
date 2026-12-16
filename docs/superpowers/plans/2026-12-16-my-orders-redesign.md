# Sargytlarym Sayfası Yeniden Tasarım — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `MyOrdersPage` görünümünü Claude Design'daki Sargytlarym artboard'una eşitlemek.

**Architecture:** Yeni `OrderStepperHorizontal` widget'ı `order_status_ui.dart`'a eklenir (dikey `OrderStepper` detay sayfası için kalır). `my_orders_page.dart` içindeki aktif ve geçmiş kartları test edilebilsin diye public yapılıp tasarıma göre yeniden düzenlenir. Cubit/veri katmanına dokunulmaz.

**Tech Stack:** Flutter, flutter_screenutil, flutter_bloc, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-16-my-orders-redesign-design.md`

## Global Constraints

- Ölçüler: canvas px ÷ 1.222 → `.w/.h/.sp` (ScreenUtil tasarımı 360×640).
- Font: `fontFamily: 'Poppins-regular'`; vurgu rengi `CustomColors.orangeColor`.
- Durum çipi renkleri `orderStatusColor` / `OrderStatusChip`'ten — yeni renk tanımlanmaz.
- `OrderDetailPage` ve dikey `OrderStepper` değişmez.
- Yalnızca dokunulan dosyalar stage edilir (`git add <dosya>`; klasör toptan değil).
- Metinler l10n'dan (`context.l10n.*`); yeni arb anahtarı yok.

## Review Focus

- Dar ekran (320 px genişlik) + "Tassyklandy" etiketi → yatay göstergede taşma/kırpılma olmamalı (Task 1 testi).
- Büyük sistem yazısı (textScaler 1.3) → aktif kartta overflow hatası olmamalı (Task 2 testi).
- `delivered` (son adım) → dört adım da aktif, son adımdan sonra çizgi yok (Task 1 testi).
- Uzun adres → aktif kartta en fazla 2 satır, ellipsis (mevcut davranış korunur).
- Geçmiş kartında adres metni hiç görünmemeli (Task 2 testi).

---

### Task 1: Yatay adım göstergesi

**Files:**
- Modify: `lib/features/order/presentation/widget/order_status_ui.dart` (dosya sonuna ekle)
- Test: `test/order_stepper_horizontal_test.dart`

**Interfaces:**
- Produces: `class OrderStepperHorizontal extends StatelessWidget { const OrderStepperHorizontal({super.key, required OrderStatus status}); }`

Görünüm (canvas): 4 sütun `Expanded`; her sütunda üstte 18.w daire (2 px kenarlık), altında 6.h boşluk ve etiket (10.sp). Aktif (`index <= status.stepIndex`): turuncu dolgu + kenarlık, içinde beyaz `Icons.check` (11.sp). Pasif: beyaz dolgu, `Colors.grey[400]` kenarlık, ikon yok, etiket `Colors.grey[500]`. Daireden sağdaki sütunun dairesine 2 px çizgi (son sütunda yok); çizgi `index < stepIndex` ise turuncu, değilse `Colors.grey[300]`. Etiket tek satır, ortalı, `FittedBox(fit: BoxFit.scaleDown)` ile küçülür. Şu anki adımın etiketi `FontWeight.w700`.

- [ ] **Step 1: Failing test yaz** (`author_item_test.dart`'taki `ScreenUtilInit(designSize: Size(360, 640))` + `MaterialApp` + `AppLocalizations` sarmalayıcısı, `locale: Locale('tr')` — `app_tr.arb` Türkmence metinleri taşır, en uzun etiket "Tassyklandy" böylece test edilir). Her iki test dosyası bu `pump` yardımcısını kendi içinde tanımlar.

```dart
testWidgets('shipped: ilk üç adım tikli, dördüncü değil', (tester) async {
  await pump(tester, const OrderStepperHorizontal(status: OrderStatus.shipped));
  expect(find.byIcon(Icons.check), findsNWidgets(3));
});
testWidgets('delivered: dört adım tikli', (tester) async {
  await pump(tester, const OrderStepperHorizontal(status: OrderStatus.delivered));
  expect(find.byIcon(Icons.check), findsNWidgets(4));
});
testWidgets('320 px genişlikte taşma yok ve 4 etiket görünür', (tester) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pump(tester, const OrderStepperHorizontal(status: OrderStatus.confirmed));
  expect(tester.takeException(), isNull);
  // dört durum etiketinin her biri findsOneWidget
});
```

- [ ] **Step 2:** `flutter test test/order_stepper_horizontal_test.dart` → FAIL (`OrderStepperHorizontal` tanımsız).
- [ ] **Step 3:** Widget'ı yukarıdaki görünüme göre yaz.
- [ ] **Step 4:** Aynı komut → PASS.
- [ ] **Step 5: Commit**

```bash
git add lib/features/order/presentation/widget/order_status_ui.dart test/order_stepper_horizontal_test.dart
git commit -m "Sargytlarym: yatay sipariş adım göstergesi eklendi"
```

### Task 2: Kartlar ve sayfa düzeni

**Files:**
- Modify: `lib/features/order/presentation/page/my_orders_page.dart`
- Test: `test/my_orders_cards_test.dart`

**Interfaces:**
- Consumes: `OrderStepperHorizontal(status:)` (Task 1), `OrderStatusChip(status:)`, `OrderCancelledBanner()`, `formatOrderDate(String)`.
- Produces: `_ActiveOrderCard` → `ActiveOrderCard({required OrderData order})`, `_OrderHistoryCard` → `OrderHistoryCard({required OrderData order})`, ikisi de `@visibleForTesting` değil, düz public (aynı dosyada kalır).

Değişiklikler (spec'teki kapsam):
- AppBar başlığı: `fontWeight` kaldır (normal), 16.sp.
- `ActiveOrderCard`: padding 13.w, radius 16, aynı turuncu kenarlık + gölge. Üst satır: ikon kutusu `padding 8.w`, `borderRadius 10`, %15 turuncu zemin, `Icons.local_shipping_outlined` 21.sp; ortada "Häzirki sargyt" (12.sp gri) + `#id` (16.sp bold); sağda **tarih yerine** `OrderStatusChip`. Sonra 10.h → iptal ise banner, değilse `OrderStepperHorizontal` → 10.h ayraç → adres satırı (değişmez) → "N sany kitap" + toplam (değişmez). Dikey boşluklar 10.h.
- "Sargyt taryhy" başlığı: 15.sp bold.
- `OrderHistoryCard`: padding 13.w, radius 13. Satır 1: `#id` 14.sp bold **siyah** + `OrderStatusChip`. 6.h. Tarih 11.sp `Colors.grey[500]`. 6.h. Satır 3: "N sany kitap" (12.sp `grey[600]`, `orderItems` boşsa da gösterilir) + toplam 14.sp bold turuncu. **Adres yok.**
- Liste aralıkları: kartlar arası 10.h, aktif kart ile başlık arası 16.h.

- [ ] **Step 1: Failing test yaz** — elle kurulmuş `OrderData` (id 1052, status shipped, address 'Mary, Baýramaly', total '620.00', 3 `OrderItemData`, createdAt '2026-11-12T10:00:00Z').

```dart
testWidgets('geçmiş kartında adres görünmez, tarih ve toplam görünür', (tester) async {
  await pump(tester, OrderHistoryCard(order: order.withStatus(OrderStatus.delivered)));
  expect(find.text('Mary, Baýramaly'), findsNothing);
  expect(find.text('12.11.2026'), findsOneWidget);
  expect(find.text('620.00 m.'), findsOneWidget);
});
testWidgets('aktif kartta durum çipi ve yatay gösterge var, tarih yok', (tester) async {
  await pump(tester, ActiveOrderCard(order: order));
  expect(find.byType(OrderStatusChip), findsOneWidget);
  expect(find.byType(OrderStepperHorizontal), findsOneWidget);
  expect(find.text('12.11.2026'), findsNothing);
  expect(find.text('Mary, Baýramaly'), findsOneWidget);
});
testWidgets('aktif kart büyük yazıda taşmaz', (tester) async {
  // MediaQuery textScaler: TextScaler.linear(1.3), ekran 360×640
  await pump(tester, ActiveOrderCard(order: order));
  expect(tester.takeException(), isNull);
});
```

- [ ] **Step 2:** `flutter test test/my_orders_cards_test.dart` → FAIL (`OrderHistoryCard` tanımsız).
- [ ] **Step 3:** Yukarıdaki değişiklikleri uygula.
- [ ] **Step 4:** `flutter test test/my_orders_cards_test.dart test/order_stepper_horizontal_test.dart` → PASS; `flutter analyze lib/features/order test` → No issues.
- [ ] **Step 5: Commit**

```bash
git add lib/features/order/presentation/page/my_orders_page.dart test/my_orders_cards_test.dart
git commit -m "Sargytlarym sayfası Claude Design tasarımına göre yenilendi"
```

### Task 3: Simülatörde göz kontrolü

- [ ] Uygulamayı çalıştır, Profil → Sargytlarym'a git; aktif kart + geçmiş listesi canvas'taki Sargytlarym artboard'u ile karşılaştırılır (ekran görüntüsü kullanıcıya gösterilir). Fark varsa Task 2'deki değerler düzeltilip ayrı commit.
- [ ] Spec + plan dosyaları commit:

```bash
git add docs/superpowers/specs/2026-12-16-my-orders-redesign-design.md docs/superpowers/plans/2026-12-16-my-orders-redesign.md
git commit -m "Sargytlarym yeniden tasarım: spec ve plan"
```

# Sargytlarym sayfası — Claude Design'a uyum

## Amaç
`MyOrdersPage`'in görünümünü Claude Design canvas'ındaki **Sargytlarym** artboard'una
(`project/Sargytlarym.dc.html`) eşitlemek. Yalnızca görsel değişiklik; veri katmanı, cubit,
sayfalama, yenileme ve detaya gidiş aynen kalır.

## Kapsam
Ölçüler canvas'ta 440 px genişlikte → ScreenUtil 360 tasarımına ÷1.222.

- **AppBar başlığı:** kalın değil, normal kalınlık, 16.sp.
- **Aktif sipariş kartı:**
  - Kamyon ikonu daire yerine yuvarlak köşeli karede (radius ~10, %15 turuncu zemin, ikon ~21.sp).
  - Sağ üstte tarih yerine durum çipi (`OrderStatusChip`).
  - Dört adım **yatay**: daireler bir çizgiyle bağlı, etiketler altında; tamamlanan ve şu anki
    adım turuncu, tamamlananlarda tik; çizgi tamamlanan adıma kadar turuncu, sonra gri.
  - Ayraç → konum ikonlu adres → "N sany kitap" + turuncu toplam (bugünkü gibi).
- **"Sargyt taryhy" başlığı:** ~15.sp kalın.
- **Geçmiş kartı:** `#id` siyah kalın + sağda durum çipi; altında gri tarih; en altta
  "N sany kitap" solda, turuncu toplam sağda. **Adres kaldırılır.** Radius 16, hafif gölge.

## Kapsam dışı
"Sargytlar / Ýörite sargytlar" sekmeleri (özel sipariş modülü kaldırıldı; geri geldiğinde eklenecek).
Detay sayfası (`OrderDetailPage`) değişmez.

## Yaklaşımlar
1. **Yatay adım göstergesi yeni bir widget (`OrderStepperHorizontal`) olarak `order_status_ui.dart`'a;
   kartlar `my_orders_page.dart` içinde yeniden düzenlenir — seçildi.** Detay sayfası mevcut dikey
   `OrderStepper`'ı kullanmaya devam eder.
2. Mevcut `OrderStepper`'ı yataya çevirmek — detay sayfasını da değiştirir, istenmedi.
3. Ayrı bir widget dosyası — tek kullanım için gereksiz.

## Builder'a kalan / Claude'un kararları
- Durum çipi renkleri mevcut `orderStatusColor`'dan gelir (detay sayfasıyla tutarlı kalsın);
  canvas'taki tonlar buna çok yakın.
- Dar ekranda yatay etiketler ("Tassyklandy") sığmazsa tek satır, `FittedBox`/küçültme ile;
  kırpılma olmamalı (dikey dizilime geçilme sebebi buydu).
- Aktif siparişte iptal durumu oluşmaz (`_findActiveOrder` final durumları dışlar); `OrderCancelledBanner`
  dalı korunur.

## Testler
Widget testi: yatay göstergede `shipped` için ilk 3 adım aktif, 4. pasif; geçmiş kartında adres
metni görünmez. `flutter analyze` temiz.

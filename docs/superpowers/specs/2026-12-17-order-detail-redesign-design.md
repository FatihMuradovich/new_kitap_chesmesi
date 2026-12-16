# Sargyt barada sayfası — Claude Design'a uyum (+ Sargytlarym adres kaldırma)

## Amaç
`OrderDetailPage`'in görünümünü canvas'taki **SargytMaglumaty** artboard'una
(`project/SargytMaglumaty.dc.html`) eşitlemek. Kullanıcı kararı: **adres ve sipariş notu
yalnızca bu sayfada** görünür — Sargytlarym aktif kartından adres kaldırılır (canvas'ta olsa da).
Veri katmanı, cubit, iptal diyaloğu ve iptal akışı aynen kalır.

## Kapsam
Ölçüler canvas px ÷ 1.222 (ScreenUtil 360×640). Kartlar: beyaz, radius 13, padding 13.w,
gölgesiz (canvas'ta gölge yok), kartlar arası 10.h.

- **AppBar başlığı:** normal kalınlık, 16.sp (Sargytlarym ile aynı).
- **Özet kartı:** `#id` 16.sp bold **siyah** + sağda `OrderStatusChip`; altında tarih-saat
  (`formatOrderDateTime`, 11.sp `grey[500]`); altında "Jemi" (14.sp `grey[700]`) ↔ toplam
  (14.sp bold turuncu). **4 adımlı gösterge kaldırılır** (kullanıcı kararı), iptal şeridi de.
- **Kitaplar kartı:** tek kart, içinde başlık `l10n.orderItems` (14.sp bold). Her satır: kapak
  39.w×52.w (`BoxFit.contain`, `grey[100]` zemin, radius 5; görsel yoksa kitap ikonu), ortada
  kitap adı (12.sp, tek satır, ellipsis) ve altında "`adet` × `birim fiyat` m." (11.sp `grey[600]`),
  sağda satır toplamı `lineTotal.toStringAsFixed(2)` + " m." (12.sp bold). Satırlar arası 8.h.
  Yazar adı ve "xN" gösterimi kaldırılır. Birim fiyat dondurulmuş `item.price` (book.price değil).
- **Adres kartı:** konum ikonu + kalın (w600) "Eltip bermek salgysy" etiketi, altında adres
  (12.sp `grey[700]`). Not varsa altında not ikonu + kalın "Bellik" + not metni (aynı stil).
- **Durum kartı:** kartın içinde başlık `l10n.orderStatusHistoryTitle` (14.sp bold). Her kayıt:
  10.w renkli nokta (`orderStatusColor`), kalın (w600, siyah) durum adı, altında
  "`aktör` · `tarih-saat`" (11.sp `grey[500]`); iptal notu varsa altında italik. Kayıtlar arası
  dikey çizgi korunur. Geçmiş boşsa kart gösterilmez.
- **İptal butonu:** yalnızca `canCancel` iken, **ekranın altına sabit** (`Scaffold.bottomNavigationBar`,
  SafeArea, yan boşluk 16.w, alt 13.h), tam genişlik, yükseklik 35.h (kullanıcı kararı), radius 10, `Colors.red`,
  beyaz bold 14.sp "Sargydy ýatyr"; iptal sürerken içinde küçük beyaz yükleme göstergesi.
- **Sargytlarym `ActiveOrderCard`:** adres satırı kaldırılır; ayraçtan sonra doğrudan
  "N sany kitap" ↔ toplam.

## Kaldırılacak kod
Dikey `OrderStepper` ve `StatusStepRow` (başka kullanımı yok). `OrderCancelledBanner` yalnızca
`ActiveOrderCard`'ın ulaşılamayan dalında kalır — korunur (önceki spec kararı).

## Kapsam dışı
Sekmeler, özel sipariş, iptal diyaloğu içeriği, hata/yükleme durumları.

## Yaklaşımlar
1. **`order_detail_page.dart` içindeki özel widget'ları yerinde yeniden düzenlemek; test için
   bölümler public yapılır (`OrderSummaryCard`, `OrderItemsCard`, `OrderDeliveryCard`,
   `OrderStatusHistoryCard`) — seçildi.** Sargytlarym'da izlenen yolla aynı.
2. Kartları ayrı dosyalara bölmek — dosya 760 satır ama tek ekranın parçaları; ayırmak bu iş için gereksiz.

## Claude'un kararları
- Gölgesiz kartlar ve 13 radius canvas'tan; Sargytlarym geçmiş kartları gölgeli kalır (onların canvas'ı öyle).
- Kitap görseli yoksa gri zemin üzerinde `Icons.menu_book_outlined`.
- Buton altta sabit olduğu için kaydırılan içeriğin sonuna buton yüksekliği kadar boşluk gerekmez
  (bottomNavigationBar body'yi zaten kısaltır).

## Testler
Widget testleri: özet kartında stepper yok, toplam ve tarih var; kitaplar kartında "2 × 130.00 m."
ve "260.00 m." görünür, yazar adı görünmez; adres kartında not yalnızca doluyken görünür; durum
kartında "Siz · …" satırı; `ActiveOrderCard`'da adres görünmez. 1.3 yazı ölçeğinde kitaplar ve
durum kartı taşmaz.

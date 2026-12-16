import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:new_kitap_chesmesi/common/widgets/error_retry_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_kitap_chesmesi/app/di.dart';
import 'package:new_kitap_chesmesi/common/constants/base_url.dart';
import 'package:new_kitap_chesmesi/common/constants/custom_colors.dart';
import 'package:new_kitap_chesmesi/common/utils/notification_helper.dart';
import 'package:new_kitap_chesmesi/common/widgets/custom_button.dart';
import 'package:new_kitap_chesmesi/features/auth/presentation/widget/custom_text_form_field.dart';
import 'package:new_kitap_chesmesi/features/order/data/data_source/order_data_source.dart';
import 'package:new_kitap_chesmesi/features/order/domain/model/order_model.dart';
import 'package:new_kitap_chesmesi/features/order/presentation/cubit/order_detail/order_detail_cubit.dart';
import 'package:new_kitap_chesmesi/features/order/presentation/cubit/order_detail/order_detail_state.dart';
import 'package:new_kitap_chesmesi/features/order/presentation/widget/order_status_ui.dart';
import 'package:new_kitap_chesmesi/localization/localization.dart';

@RoutePage()
class OrderDetailPage extends StatelessWidget {
  final int orderId;

  const OrderDetailPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di<OrderDetailCubit>()..load(orderId),
      child: _OrderDetailView(orderId: orderId),
    );
  }
}

class _OrderDetailView extends StatelessWidget {
  const _OrderDetailView({required this.orderId});

  final int orderId;

  Future<void> _confirmCancel(BuildContext context, OrderData order) async {
    final cubit = context.read<OrderDetailCubit>();

    // Vazgeçildiyse null, onaylandıysa (boş olabilen) sebep metni döner.
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _CancelOrderDialog(),
    );
    if (reason == null || !context.mounted) return;

    final result = await cubit.cancel(order.id, reason: reason);
    if (!context.mounted) return;

    if (result.success) {
      NotificationHelper.showSuccess(
        context,
        context.l10n.orderCancelledSuccess,
      );
    } else {
      NotificationHelper.showError(
          context, _cancelErrorMessage(context, result));
    }
  }

  String _cancelErrorMessage(BuildContext context, OrderCancelResult result) {
    // Geliştirirken backend'in gerçek sebebini görmek şart; son kullanıcıya
    // teknik mesaj gösterilmez (ORDER-API.md §3).
    if (kDebugMode && result.rawMessage != null) {
      return '[${result.statusCode}] ${result.rawMessage}';
    }
    switch (result.statusCode) {
      case 400:
        return context.l10n.orderCannotBeCancelled;
      case 401:
        return context.l10n.sessionExpired;
      case 404:
        return context.l10n.orderNotFound;
      default:
        return context.l10n.errorMessage;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          context.l10n.orderDetailTitle,
          style: TextStyle(
            fontFamily: 'Poppins-regular',
            fontSize: 16.sp,
          ),
        ),
      ),
      bottomNavigationBar: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          final OrderData order;
          final bool isCancelling;
          if (state is OrderDetailCancelling) {
            order = state.order;
            isCancelling = true;
          } else if (state is OrderDetailLoaded) {
            order = state.order;
            isCancelling = false;
          } else {
            return const SizedBox.shrink();
          }
          if (!order.canCancel) return const SizedBox.shrink();
          return OrderCancelBar(
            isCancelling: isCancelling,
            onCancel: () => _confirmCancel(context, order),
          );
        },
      ),
      body: BlocBuilder<OrderDetailCubit, OrderDetailState>(
        builder: (context, state) {
          if (state is OrderDetailLoading || state is OrderDetailInitial) {
            return Center(
              child: CircularProgressIndicator(
                color: CustomColors.orangeColor,
              ),
            );
          }

          if (state is OrderDetailError) {
            return _DetailError(
              statusCode: state.statusCode,
              onRetry: () => context.read<OrderDetailCubit>().load(orderId),
            );
          }

          final OrderData order;
          if (state is OrderDetailCancelling) {
            order = state.order;
          } else if (state is OrderDetailLoaded) {
            order = state.order;
          } else {
            return const SizedBox.shrink();
          }

          return RefreshIndicator(
            color: CustomColors.orangeColor,
            onRefresh: () => context.read<OrderDetailCubit>().load(orderId),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OrderSummaryCard(order: order),
                  SizedBox(height: 10.h),
                  if (order.orderItems.isNotEmpty) ...[
                    OrderItemsCard(items: order.orderItems),
                    SizedBox(height: 10.h),
                  ],
                  OrderDeliveryCard(order: order),
                  if (order.statusHistory.isNotEmpty) ...[
                    SizedBox(height: 10.h),
                    OrderStatusHistoryCard(history: order.statusHistory),
                  ],
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// İptal onayı + opsiyonel sebep alanı.
///
/// Controller'ı bu widget'ın kendi `State`'i sahiplenir: `dispose()` route gerçekten
/// yok edildiğinde, yani kapanma animasyonu bittikten sonra çalışır. Controller'ı
/// `showDialog` döner dönmez elle dispose etmek, hâlâ ağaçta olan `EditableText`
/// odağını kaybederken `clearComposing()` çağırdığı için exception fırlatıyordu.
class _CancelOrderDialog extends StatefulWidget {
  const _CancelOrderDialog();

  @override
  State<_CancelOrderDialog> createState() => _CancelOrderDialogState();
}

class _CancelOrderDialogState extends State<_CancelOrderDialog> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // Klavye açılınca içerik taşmasın.
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      backgroundColor: Colors.white,
      title: Text(
        context.l10n.cancelOrderConfirmTitle,
        style: TextStyle(
          fontFamily: 'Poppins-regular',
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.cancelOrderConfirmMessage,
            style: TextStyle(
              fontFamily: 'Poppins-regular',
              fontSize: 14.sp,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 16.h),
          CustomTextFormField(
            controller: _reasonController,
            isPrefix: false,
            isCalendar: false,
            isPassword: false,
            maxLines: 3,
            hintText: context.l10n.cancelReasonHint,
            textInputAction: TextInputAction.done,
            formatters: [
              LengthLimitingTextInputFormatter(
                OrderDataSource.maxCancelReasonLength,
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            context.l10n.no,
            style: TextStyle(
              fontFamily: 'Poppins-regular',
              fontSize: 14.sp,
              color: Colors.grey[700],
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_reasonController.text),
          child: Text(
            context.l10n.yes,
            style: TextStyle(
              fontFamily: 'Poppins-regular',
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.statusCode, required this.onRetry});

  final int? statusCode;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (statusCode != 404) return ErrorRetryView(onRetry: onRetry);
    final message = context.l10n.orderNotFound;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              statusCode == 404
                  ? Icons.receipt_long_outlined
                  : Icons.wifi_off_rounded,
              size: 40.sp,
              color: Colors.grey[400],
            ),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins-regular',
                fontSize: 14.sp,
                color: Colors.grey[700],
              ),
            ),
            if (statusCode != 404) ...[
              SizedBox(height: 16.h),
              TextButton(
                onPressed: onRetry,
                child: Text(
                  context.l10n.tryAgain,
                  style: TextStyle(
                    fontFamily: 'Poppins-regular',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: CustomColors.orangeColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(13.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: child,
    );
  }
}

/// Sipariş özeti: numara + durum çipi, tarih-saat ve toplam.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key, required this.order});

  final OrderData order;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '#${order.id}',
                style: TextStyle(
                  fontFamily: 'Poppins-regular',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              OrderStatusChip(status: order.status),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            formatOrderDateTime(order.createdAt),
            style: TextStyle(
              fontFamily: 'Poppins-regular',
              fontSize: 11.sp,
              color: Colors.grey[500],
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.orderTotal,
                style: TextStyle(
                  fontFamily: 'Poppins-regular',
                  fontSize: 14.sp,
                  color: Colors.grey[700],
                ),
              ),
              Text(
                '${order.total} m.',
                style: TextStyle(
                  fontFamily: 'Poppins-regular',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: CustomColors.orangeColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Sipariş kalemleri: tek kart, her satırda kapak, ad, adet × fiyat ve satır toplamı.
class OrderItemsCard extends StatelessWidget {
  const OrderItemsCard({super.key, required this.items});

  final List<OrderItemData> items;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.orderItems,
            style: TextStyle(
              fontFamily: 'Poppins-regular',
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10.h),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(height: 8.h),
            _OrderItemRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item});

  final OrderItemData item;

  @override
  Widget build(BuildContext context) {
    final book = item.book;
    final imagePath =
        book != null && book.images.isNotEmpty ? book.images.first.path : null;

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Container(
            width: 39.w,
            height: 52.w,
            color: Colors.grey[100],
            child: imagePath == null
                ? Center(
                    child: Icon(
                      Icons.menu_book_outlined,
                      color: Colors.grey[400],
                      size: 20.sp,
                    ),
                  )
                : CachedNetworkImage(
                    imageUrl: '${BaseUrl.baseUrl}$imagePath',
                    fit: BoxFit.contain,
                    placeholder: (context, url) => Center(
                      child: CircularProgressIndicator(
                        color: CustomColors.orangeColor,
                        strokeWidth: 2,
                      ),
                    ),
                    errorWidget: (context, url, error) => Icon(
                      Icons.error,
                      color: Colors.grey[400],
                    ),
                  ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book?.name ?? '#${item.bookId}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Poppins-regular',
                  fontSize: 12.sp,
                ),
              ),
              // Sipariş anındaki dondurulmuş fiyat — book.price DEĞİL.
              Text(
                '${item.quantity} × ${item.priceValue.toStringAsFixed(2)} m.',
                style: TextStyle(
                  fontFamily: 'Poppins-regular',
                  fontSize: 11.sp,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          '${item.lineTotal.toStringAsFixed(2)} m.',
          style: TextStyle(
            fontFamily: 'Poppins-regular',
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// Teslimat: adres ve (doluysa) sipariş notu.
class OrderDeliveryCard extends StatelessWidget {
  const OrderDeliveryCard({super.key, required this.order});

  final OrderData order;

  @override
  Widget build(BuildContext context) {
    final desc = order.desc;
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DeliveryRow(
            icon: Icons.location_on_outlined,
            label: context.l10n.deliveryAddress,
            value: order.address.isEmpty ? '-' : order.address,
          ),
          if (desc != null && desc.isNotEmpty) ...[
            SizedBox(height: 10.h),
            _DeliveryRow(
              icon: Icons.sticky_note_2_outlined,
              label: context.l10n.note,
              value: desc,
            ),
          ],
        ],
      ),
    );
  }
}

class _DeliveryRow extends StatelessWidget {
  const _DeliveryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18.sp, color: Colors.grey[500]),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins-regular',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'Poppins-regular',
                  fontSize: 12.sp,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Sipariş durum geçmişi — kayıtlar API'den tarihe göre artan gelir.
class OrderStatusHistoryCard extends StatelessWidget {
  const OrderStatusHistoryCard({super.key, required this.history});

  final List<OrderStatusHistory> history;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.orderStatusHistoryTitle,
            style: TextStyle(
              fontFamily: 'Poppins-regular',
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10.h),
          for (var i = 0; i < history.length; i++)
            _StatusHistoryRow(
              entry: history[i],
              isLast: i == history.length - 1,
            ),
        ],
      ),
    );
  }
}

class _StatusHistoryRow extends StatelessWidget {
  const _StatusHistoryRow({required this.entry, required this.isLast});

  final OrderStatusHistory entry;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final note = entry.note;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10.w,
                height: 10.w,
                margin: EdgeInsets.only(top: 4.h),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: orderStatusColor(entry.status),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: Colors.grey[300]),
                ),
            ],
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orderStatusLabel(context, entry.status),
                    style: TextStyle(
                      fontFamily: 'Poppins-regular',
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    '${orderActorLabel(context, entry.actorType)} · '
                    '${formatOrderDateTime(entry.createdAt)}',
                    style: TextStyle(
                      fontFamily: 'Poppins-regular',
                      fontSize: 11.sp,
                      color: Colors.grey[500],
                    ),
                  ),
                  if (note != null && note.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      note,
                      style: TextStyle(
                        fontFamily: 'Poppins-regular',
                        fontSize: 11.sp,
                        color: Colors.grey[700],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ekranın altına sabitlenen iptal butonu.
class OrderCancelBar extends StatelessWidget {
  const OrderCancelBar({
    super.key,
    required this.isCancelling,
    required this.onCancel,
  });

  final bool isCancelling;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 13.h),
        child: SizedBox(
          width: double.infinity,
          height: 43.h,
          child: CustomButton(
            backgroundColor: Colors.red,
            onTap: isCancelling ? null : onCancel,
            child: isCancelling
                ? SizedBox(
                    width: 20.w,
                    height: 20.w,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    context.l10n.cancelOrder,
                    style: TextStyle(
                      fontFamily: 'Poppins-regular',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

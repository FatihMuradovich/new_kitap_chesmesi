import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:new_kitap_chesmesi/features/order/domain/model/order_api_exception.dart';
import 'package:new_kitap_chesmesi/features/order/domain/model/order_model.dart';
import 'package:new_kitap_chesmesi/features/order/domain/repository/order_repository.dart';
import 'order_detail_state.dart';

class OrderDetailCubit extends Cubit<OrderDetailState> {
  final OrderRepository orderRepository;

  OrderDetailCubit({required this.orderRepository})
      : super(OrderDetailInitial());

  Future<void> load(int orderId) async {
    emit(OrderDetailLoading());
    try {
      final order = await orderRepository.getOrderById(orderId);
      emit(OrderDetailLoaded(order));
    } catch (e) {
      log('Sipariş detayı yüklenemedi (id: $orderId): ${_describe(e)}',
          name: 'OrderDetail');
      emit(OrderDetailError(statusCode: _statusCodeOf(e)));
    }
  }

  Future<OrderCancelResult> cancel(int orderId, {String? reason}) async {
    final currentState = state;
    if (currentState is! OrderDetailLoaded) {
      return const OrderCancelResult.failure();
    }

    emit(OrderDetailCancelling(currentState.order));
    try {
      await orderRepository.cancelOrder(orderId, reason: reason);
    } catch (e) {
      log('Sipariş iptali başarısız (id: $orderId): ${_describe(e)}',
          name: 'OrderDetail');
      // 400: sipariş arada ilerlemiş (ör. kargoya verilmiş) ya da zaten iptal
      // edilmiş olabilir. Ekrandaki eski durumda kalırsak "iptal et" butonu
      // yanlışlıkla durur — gerçek durumu çek.
      final fallback = currentState.order;
      emit(OrderDetailLoaded(
        _statusCodeOf(e) == 400 ? await _freshOrderOr(orderId, fallback) : fallback,
      ));
      return OrderCancelResult.failure(
        statusCode: _statusCodeOf(e),
        rawMessage: _rawMessageOf(e),
      );
    }

    // İptal yanıtı `statusHistory` içermiyor (ORDER-API.md §5.7) — detayı yeniden
    // çekmek zorundayız. Çağrı başarısız olsa bile iptal gerçekleşti: ekrandaki
    // siparişi iptal edilmiş olarak göster ki buton kalksın.
    emit(OrderDetailLoaded(
      await _freshOrderOr(
        orderId,
        currentState.order.withStatus(OrderStatus.cancelled),
      ),
    ));
    return const OrderCancelResult.success();
  }

  /// Güncel siparişi çeker; olmazsa [fallback] döner.
  Future<OrderData> _freshOrderOr(int orderId, OrderData fallback) async {
    try {
      return await orderRepository.getOrderById(orderId);
    } catch (e) {
      log('Sipariş detayı tazelenemedi (id: $orderId): ${_describe(e)}',
          name: 'OrderDetail');
      return fallback;
    }
  }

  int? _statusCodeOf(Object e) => e is OrderApiException ? e.statusCode : null;

  String? _rawMessageOf(Object e) =>
      e is OrderApiException ? e.rawMessage : e.toString();

  String _describe(Object e) =>
      e is OrderApiException ? '${e.statusCode} — ${e.rawMessage}' : e.toString();
}

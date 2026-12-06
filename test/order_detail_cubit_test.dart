import 'package:flutter_test/flutter_test.dart';
import 'package:new_kitap_chesmesi/features/order/domain/model/order_api_exception.dart';
import 'package:new_kitap_chesmesi/features/order/domain/model/order_model.dart';
import 'package:new_kitap_chesmesi/features/order/domain/repository/order_repository.dart';
import 'package:new_kitap_chesmesi/features/order/presentation/cubit/order_detail/order_detail_cubit.dart';
import 'package:new_kitap_chesmesi/features/order/presentation/cubit/order_detail/order_detail_state.dart';

OrderData _order(OrderStatus status) => OrderData(
      id: 7,
      total: '100',
      status: status,
      address: 'A',
      createdAt: '',
      updatedAt: '',
      orderItems: const [],
    );

/// Sunucudaki gerçek durumu `serverStatus` ile taklit eder.
class _FakeOrderRepository implements OrderRepository {
  OrderStatus serverStatus = OrderStatus.pending;
  Object? cancelError;
  Object? getByIdError;

  @override
  Future<OrderData> getOrderById(int id) async {
    if (getByIdError != null) throw getByIdError!;
    return _order(serverStatus);
  }

  @override
  Future<OrderData> cancelOrder(int id, {String? reason}) async {
    if (cancelError != null) throw cancelError!;
    serverStatus = OrderStatus.cancelled;
    return _order(OrderStatus.cancelled);
  }

  @override
  Future<OrderResponse> createOrder(OrderRequest orderRequest) =>
      throw UnimplementedError();

  @override
  Future<OrdersPage> getMyOrders({int? page, int? limit, OrderStatus? status}) =>
      throw UnimplementedError();
}

OrderData _shownOrder(OrderDetailCubit cubit) =>
    (cubit.state as OrderDetailLoaded).order;

void main() {
  group('OrderDetailCubit.cancel — ekran sunucudaki gerçek durumu göstermeli',
      () {
    test('iptal 400 dönerse (admin arada kargoya verdi) detay tazelenir', () async {
      final repo = _FakeOrderRepository();
      final cubit = OrderDetailCubit(orderRepository: repo);
      await cubit.load(7);
      expect(_shownOrder(cubit).canCancel, isTrue);

      // Kullanıcı ekranı açıkken admin siparişi kargoya verdi.
      repo.serverStatus = OrderStatus.shipped;
      repo.cancelError = const OrderApiException(
        statusCode: 400,
        rawMessage: "Order with status 'Shipped' can no longer be cancelled.",
      );

      final result = await cubit.cancel(7);

      expect(result.success, isFalse);
      expect(result.statusCode, 400);
      // Buton artık görünmemeli.
      expect(_shownOrder(cubit).status, OrderStatus.shipped);
      expect(_shownOrder(cubit).canCancel, isFalse);
    });

    test('iptal başarılı ama detay tazeleme başarısızsa buton yine de kalkar',
        () async {
      final repo = _FakeOrderRepository();
      final cubit = OrderDetailCubit(orderRepository: repo);
      await cubit.load(7);

      // İptal geçer, ardından detay çağrısı ağ hatasıyla düşer.
      repo.getByIdError = const OrderApiException(statusCode: null);

      final result = await cubit.cancel(7);

      expect(result.success, isTrue);
      // Sipariş iptal edildi; ekranda hâlâ "iptal et" butonu olmamalı.
      expect(_shownOrder(cubit).canCancel, isFalse);
      expect(_shownOrder(cubit).status, OrderStatus.cancelled);
      // Sipariş içeriği (adres vb.) iptal yanıtı yüzünden silinmemeli.
      expect(_shownOrder(cubit).address, 'A');
    });

    test('ağ hatasıyla iptal başarısızsa sipariş olduğu gibi kalır ve buton durur',
        () async {
      final repo = _FakeOrderRepository();
      final cubit = OrderDetailCubit(orderRepository: repo);
      await cubit.load(7);
      repo.cancelError = const OrderApiException(statusCode: null);

      final result = await cubit.cancel(7);

      expect(result.success, isFalse);
      // Sipariş gerçekten hâlâ Pending: kullanıcı tekrar deneyebilmeli.
      expect(_shownOrder(cubit).status, OrderStatus.pending);
      expect(_shownOrder(cubit).canCancel, isTrue);
    });
  });
}

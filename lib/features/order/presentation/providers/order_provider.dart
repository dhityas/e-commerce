import 'package:apk_marketplace_tidiart/features/order/data/order_local_db.dart'
    as local_db;
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum OrderStatus { packing, shipped, completed }

extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.packing:
        return 'Dikemas';
      case OrderStatus.shipped:
        return 'Dikirim';
      case OrderStatus.completed:
        return 'Selesai';
    }
  }
}

enum OrderFilterTab { all, packed, shipped, completed }

extension OrderFilterTabLabel on OrderFilterTab {
  String get label {
    switch (this) {
      case OrderFilterTab.all:
        return 'ALL';
      case OrderFilterTab.packed:
        return 'Dikemas';
      case OrderFilterTab.shipped:
        return 'Dikirim';
      case OrderFilterTab.completed:
        return 'Selesai';
    }
  }
}

class OrderModel {
  OrderModel({
    required this.localOrderId,
    required this.id,
    required this.storeName,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.status,
    required this.deliveryEstimate,
    required this.imageUrl,
    required this.variantInfo,
    required this.totalOrderPrice,
    required this.searchableProductNames,
    required this.createdAt,
    required this.shippedAt,
    required this.completionDueAt,
    required this.canConfirmReceived,
  });

  final int localOrderId;
  final String id;
  final String storeName;
  final String productName;
  final double price;
  final int quantity;
  final OrderStatus status;
  final String deliveryEstimate;
  final String imageUrl;
  final String variantInfo;
  final double totalOrderPrice;
  final String searchableProductNames;
  final DateTime createdAt;
  final DateTime shippedAt;
  final DateTime completionDueAt;
  final bool canConfirmReceived;
}

class OrderFilterNotifier extends Notifier<OrderFilterTab> {
  @override
  OrderFilterTab build() => OrderFilterTab.all;

  void setFilter(OrderFilterTab filter) {
    if (state == filter) {
      return;
    }
    state = filter;
  }
}

final orderFilterProvider =
    NotifierProvider<OrderFilterNotifier, OrderFilterTab>(
      OrderFilterNotifier.new,
    );

final orderSearchProvider = StateProvider<String>((ref) => '');

final myOrdersListProvider = FutureProvider.autoDispose<List<OrderModel>>((
  ref,
) async {
  final db = ref.watch(local_db.orderLocalDbProvider);
  final summaries = await db.getOrders();
  if (summaries.isEmpty) {
    return const <OrderModel>[];
  }

  final now = DateTime.now();
  final models = <OrderModel>[];
  for (final summary in summaries) {
    final detail = await db.getOrderDetail(summary.id);
    if (detail == null) {
      continue;
    }

    final firstItem = detail.items.isNotEmpty ? detail.items.first : null;
    final productName = firstItem?.productName.trim().isNotEmpty == true
        ? firstItem!.productName.trim()
        : 'Produk';
    final imageUrl = firstItem?.imageUrl.trim() ?? '';
    final subtitle = firstItem?.subtitle.trim() ?? '';
    final material = firstItem?.material.trim() ?? '';

    final variantParts = <String>[
      if (subtitle.isNotEmpty) subtitle,
      if (material.isNotEmpty) material,
      if (detail.items.length > 1) '+${detail.items.length - 1} produk lain',
    ];

    final searchableNames = detail.items
        .map((item) => item.productName.trim())
        .where((name) => name.isNotEmpty)
        .join(' ');

    final status = _mapStatus(summary.status);
    final shippedAt = summary.createdAt.add(
      Duration(days: _shippingLeadDays(summary.id)),
    );
    final completionDueAt = shippedAt.add(
      Duration(days: _completionLeadDays(summary.id)),
    );
    final canConfirmReceived =
        status == OrderStatus.shipped && !now.isBefore(completionDueAt);

    models.add(
      OrderModel(
        localOrderId: summary.id,
        id: summary.orderCode,
        storeName: 'Tidiart Marketplace',
        productName: productName,
        price: firstItem?.price ?? 0,
        quantity: firstItem?.quantity ?? 0,
        status: status,
        deliveryEstimate: detail.shippingEta,
        imageUrl: imageUrl,
        variantInfo: variantParts.isEmpty ? '-' : variantParts.join(' | '),
        totalOrderPrice: summary.totalAmount,
        searchableProductNames: searchableNames,
        createdAt: summary.createdAt,
        shippedAt: shippedAt,
        completionDueAt: completionDueAt,
        canConfirmReceived: canConfirmReceived,
      ),
    );
  }

  return models;
});

final filteredMyOrdersProvider = FutureProvider.autoDispose<List<OrderModel>>((
  ref,
) async {
  final orders = await ref.watch(myOrdersListProvider.future);
  final filter = ref.watch(orderFilterProvider);
  final searchQuery = ref.watch(orderSearchProvider).trim().toLowerCase();

  return orders
      .where((order) {
        final statusMatch = switch (filter) {
          OrderFilterTab.all => true,
          OrderFilterTab.packed => order.status == OrderStatus.packing,
          OrderFilterTab.shipped => order.status == OrderStatus.shipped,
          OrderFilterTab.completed => order.status == OrderStatus.completed,
        };

        final searchHaystack = [
          order.productName,
          order.searchableProductNames,
          order.id,
        ].join(' ').toLowerCase();
        final searchMatch =
            searchQuery.isEmpty || searchHaystack.contains(searchQuery);

        return statusMatch && searchMatch;
      })
      .toList(growable: false);
});

final confirmOrderReceivedProvider = FutureProvider.family
    .autoDispose<bool, int>((ref, orderId) async {
      final success = await ref
          .watch(local_db.orderLocalDbProvider)
          .confirmOrderDelivered(orderId);
      if (success) {
        ref.invalidate(myOrdersListProvider);
        ref.invalidate(filteredMyOrdersProvider);
      }
      return success;
    });

int _shippingLeadDays(int orderId) => 1 + (orderId % 3);

int _completionLeadDays(int orderId) => 2 + (orderId % 3);

OrderStatus _mapStatus(String rawStatus) {
  final value = rawStatus.toLowerCase();
  if (value.contains('ship')) {
    return OrderStatus.shipped;
  }
  if (value.contains('complete') ||
      value.contains('done') ||
      value.contains('delivered')) {
    return OrderStatus.completed;
  }
  return OrderStatus.packing;
}

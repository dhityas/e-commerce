import 'package:apk_marketplace_tidiart/shared/models/cart_item_model.dart';

enum OrderStatus { paymentVerified, production, carving, qc, packing, shipped }

class OrderModel {
  const OrderModel({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.previewPhotoUrl,
  });

  final String id;
  final List<CartItemModel> items;
  final double totalAmount;
  final OrderStatus status;
  final DateTime createdAt;
  final String? previewPhotoUrl;

  OrderModel copyWith({
    String? id,
    List<CartItemModel>? items,
    double? totalAmount,
    OrderStatus? status,
    DateTime? createdAt,
    String? previewPhotoUrl,
  }) {
    return OrderModel(
      id: id ?? this.id,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      previewPhotoUrl: previewPhotoUrl ?? this.previewPhotoUrl,
    );
  }
}

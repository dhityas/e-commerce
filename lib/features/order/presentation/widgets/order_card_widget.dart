import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/order/presentation/providers/order_provider.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/app_cached_image.dart';
import 'package:flutter/material.dart';

class OrderCardWidget extends StatelessWidget {
  const OrderCardWidget({
    super.key,
    required this.order,
    required this.onContactSeller,
    this.onConfirmReceived,
    this.onTap,
  });

  final OrderModel order;
  final VoidCallback onContactSeller;
  final VoidCallback? onConfirmReceived;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSoft),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.storefront_outlined, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.storeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _OrderStatusChip(status: order.status),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                order.id,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Divider(height: AppSpacing.md * 1.5),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCachedImage(
                    imageUrl: order.imageUrl,
                    width: 68,
                    height: 68,
                    borderRadius: 10,
                    fit: BoxFit.cover,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          order.variantInfo,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Jumlah: ${order.quantity}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _PriceRow(label: 'Harga', value: formatIdr(order.price)),
              const SizedBox(height: 2),
              _PriceRow(
                label: 'Total Pesanan',
                value: formatIdr(order.totalOrderPrice),
                emphasized: true,
              ),
              const SizedBox(height: 4),
              Text(
                order.deliveryEstimate,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  if (order.canConfirmReceived && onConfirmReceived != null)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onConfirmReceived,
                        icon: const Icon(Icons.inventory_2_outlined, size: 16),
                        label: const Text('Pesanan Diterima'),
                      ),
                    ),
                  if (order.canConfirmReceived && onConfirmReceived != null)
                    const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onContactSeller,
                      icon: const Icon(Icons.chat_bubble_outline, size: 16),
                      label: const Text('Contact Seller'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderStatusChip extends StatelessWidget {
  const _OrderStatusChip({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, textColor) = switch (status) {
      OrderStatus.packing => (const Color(0xFFFFF5DD), const Color(0xFF8A5A00)),
      OrderStatus.shipped => (const Color(0xFFE8F1FF), const Color(0xFF184B9A)),
      OrderStatus.completed => (
        const Color(0xFFE7F8ED),
        const Color(0xFF1B7A45),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final textStyle = emphasized
        ? Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.mahoganyRed,
            fontWeight: FontWeight.w700,
          )
        : Theme.of(context).textTheme.bodyMedium;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(value, style: textStyle),
      ],
    );
  }
}

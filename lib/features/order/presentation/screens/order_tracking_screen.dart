import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/order/data/order_local_db.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/empty_state.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/luxury_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key, this.orderId});

  final int? orderId;

  static const List<String> statuses = [
    'Payment Verified',
    'Production',
    'Carving',
    'QC',
    'Packing',
    'Shipped',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const int currentStep = 3;
    final orderDetailAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Order Tracking')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: orderDetailAsync.when(
          data: (detail) {
            if (detail == null) {
              return const AppEmptyState(
                title: 'Order Belum Tersedia',
                message: 'Belum ada pesanan yang dapat dilacak.',
                icon: Icons.inventory_2_outlined,
              );
            }

            return ListView(
              children: [
                LuxuryCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pesanan yang Sedang Dilacak',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Kode: ${detail.summary.orderCode}'),
                      const SizedBox(height: 4),
                      Text(
                        'Tanggal: ${DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(detail.summary.createdAt)}',
                      ),
                      const SizedBox(height: 4),
                      Text('Alamat: ${detail.shippingAddress}'),
                      const SizedBox(height: 4),
                      Text('Pengiriman: ${detail.summary.shippingMethod}'),
                      const SizedBox(height: 4),
                      Text('ETA: ${detail.shippingEta}'),
                      const SizedBox(height: 4),
                      Text('Total: ${formatIdr(detail.summary.totalAmount)}'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LuxuryCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Item Pesanan',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ...detail.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.productName} x${item.quantity}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatIdr(item.price * item.quantity),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (item.note != null &&
                                  item.note!.trim().isNotEmpty)
                                Text(
                                  'Catatan: ${item.note}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LuxuryCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status Produksi',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...List.generate(statuses.length, (index) {
                        final isCompleted = index <= currentStep;
                        return _TimelineItem(
                          title: statuses[index],
                          isCompleted: isCompleted,
                          isLast: index == statuses.length - 1,
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Integrasi tracking ekspedisi akan diaktifkan.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: const Text('Track Package'),
                ),
                const SizedBox(height: AppSpacing.sm),
                ElevatedButton.icon(
                  onPressed: () {
                    context.push('/chat-dummy', extra: 'Customer Support');
                  },
                  icon: const Icon(Icons.support_agent_outlined),
                  label: const Text('Chat Support'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => context.go('/orders'),
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('Pesanan Saya'),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: AppEmptyState(
              title: 'Gagal Memuat Tracking',
              message: error.toString(),
              actionLabel: 'Muat Ulang',
              onAction: () => ref.invalidate(orderDetailProvider(orderId)),
              icon: Icons.error_outline,
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.isCompleted,
    required this.isLast,
  });

  final String title;
  final bool isCompleted;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final indicatorColor = isCompleted
        ? AppColors.emerald
        : AppColors.borderSoft;
    final textColor = isCompleted
        ? AppColors.textPrimary
        : AppColors.textSecondary;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: indicatorColor,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: indicatorColor.withValues(alpha: 0.45),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: textColor,
                fontWeight: isCompleted ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

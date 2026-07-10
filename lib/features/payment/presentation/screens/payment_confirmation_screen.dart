import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/cart/presentation/providers/cart_provider.dart';
import 'package:apk_marketplace_tidiart/features/order/data/order_local_db.dart';
import 'package:apk_marketplace_tidiart/features/order/presentation/providers/order_provider.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/luxury_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PaymentConfirmationScreen extends ConsumerWidget {
  const PaymentConfirmationScreen({
    super.key,
    required this.paymentMethod,
    required this.totalAmount,
    required this.shippingAddress,
    required this.shippingMethod,
    required this.shippingEta,
    required this.shippingFee,
    required this.packingFee,
    required this.insuranceFee,
    required this.orderNote,
    required this.itemNotes,
    this.selectedProductIds,
  });

  final String paymentMethod;
  final double totalAmount;
  final String shippingAddress;
  final String shippingMethod;
  final String shippingEta;
  final double shippingFee;
  final double packingFee;
  final double insuranceFee;
  final String orderNote;
  final Map<String, String> itemNotes;
  final List<String>? selectedProductIds;

  static const Map<String, String> _bankAccounts = <String, String>{
    'BCA': '123-456-7890 a.n. PT TIDIART NUSANTARA',
    'Mandiri': '987-654-3210 a.n. PT TIDIART NUSANTARA',
  };

  bool get isQris => paymentMethod.toUpperCase() == 'QRIS';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountInfo = _bankAccounts[paymentMethod] ?? _bankAccounts['BCA']!;

    return Scaffold(
      appBar: AppBar(title: const Text('Konfirmasi Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          LuxuryCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Pembayaran',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  formatIdr(totalAmount),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.mahoganyRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LuxuryCard(
            child: isQris
                ? _QrisPaymentCard(totalAmount: totalAmount)
                : _BankPaymentCard(
                    bankName: paymentMethod,
                    accountInfo: accountInfo,
                    totalAmount: totalAmount,
                  ),
          ),
          const SizedBox(height: AppSpacing.md),
          LuxuryCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ringkasan Pengiriman',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('Alamat: $shippingAddress'),
                const SizedBox(height: 6),
                Text('Metode: $shippingMethod ($shippingEta)'),
                const SizedBox(height: 6),
                Text('Ongkir: ${formatIdr(shippingFee)}'),
                const SizedBox(height: 6),
                Text('Packing Kayu: ${formatIdr(packingFee)}'),
                const SizedBox(height: 6),
                Text('Insurance: ${formatIdr(insuranceFee)}'),
                if (orderNote.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Catatan pesanan: $orderNote'),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Setelah pembayaran berhasil, lanjutkan ke informasi pesanan.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: () async {
              final cartItems = ref.read(cartProvider);
              final hasSelectionPayload = selectedProductIds != null;
              final selectedIds = (selectedProductIds ?? const <String>[])
                  .toSet();
              final orderItems = hasSelectionPayload
                  ? cartItems
                        .where((item) => selectedIds.contains(item.product.id))
                        .toList(growable: false)
                  : cartItems;

              if (orderItems.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Keranjang kosong.')),
                );
                return;
              }

              await ref
                  .read(orderLocalDbProvider)
                  .createOrder(
                    items: orderItems,
                    totalAmount: totalAmount,
                    paymentMethod: paymentMethod,
                    shippingAddress: shippingAddress,
                    shippingMethod: shippingMethod,
                    shippingEta: shippingEta,
                    shippingFee: shippingFee,
                    packingFee: packingFee,
                    insuranceFee: insuranceFee,
                    orderNote: orderNote.trim().isEmpty
                        ? null
                        : orderNote.trim(),
                    itemNotes: itemNotes,
                  );
              final createdOrder = await ref
                  .read(orderLocalDbProvider)
                  .getLatestOrder();
              ref.invalidate(myOrdersListProvider);
              ref.invalidate(filteredMyOrdersProvider);

              if (!hasSelectionPayload) {
                ref.read(cartProvider.notifier).clear();
              } else {
                ref.read(cartProvider.notifier).removeProducts(selectedIds);
              }
              if (!context.mounted) {
                return;
              }
              final orderId = createdOrder?.id;
              context.push(
                orderId == null
                    ? '/order-tracking'
                    : '/order-tracking?orderId=$orderId',
              );
            },
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Saya Sudah Bayar'),
          ),
        ],
      ),
    );
  }
}

class _BankPaymentCard extends StatelessWidget {
  const _BankPaymentCard({
    required this.bankName,
    required this.accountInfo,
    required this.totalAmount,
  });

  final String bankName;
  final String accountInfo;
  final double totalAmount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transfer Bank $bankName',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Nomor Rekening',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        SelectableText(
          accountInfo,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Nominal transfer: ${formatIdr(totalAmount)}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}

class _QrisPaymentCard extends StatelessWidget {
  const _QrisPaymentCard({required this.totalAmount});

  final double totalAmount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pembayaran QRIS', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Container(
          height: 260,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.borderSoft),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 170,
                height: 170,
                child: CustomPaint(painter: _QrPainter()),
              ),
              SizedBox(height: AppSpacing.xs),
              Text('Scan QRIS untuk membayar'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Nominal: ${formatIdr(totalAmount)}',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter();

  static const int _size = 29;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final moduleSize = size.width / _size;

    for (int y = 0; y < _size; y++) {
      for (int x = 0; x < _size; x++) {
        if (!_isDark(x, y)) {
          continue;
        }
        canvas.drawRect(
          Rect.fromLTWH(x * moduleSize, y * moduleSize, moduleSize, moduleSize),
          paint,
        );
      }
    }
  }

  bool _isDark(int x, int y) {
    if (_isFinderBlock(x, y, 0, 0) ||
        _isFinderBlock(x, y, _size - 7, 0) ||
        _isFinderBlock(x, y, 0, _size - 7)) {
      return true;
    }
    if (_isFinderGap(x, y, 0, 0) ||
        _isFinderGap(x, y, _size - 7, 0) ||
        _isFinderGap(x, y, 0, _size - 7)) {
      return false;
    }
    return ((x * 17 + y * 31 + x * y) % 7) < 3;
  }

  bool _isFinderBlock(int x, int y, int startX, int startY) {
    final insideX = x >= startX && x < startX + 7;
    final insideY = y >= startY && y < startY + 7;
    if (!insideX || !insideY) {
      return false;
    }
    final localX = x - startX;
    final localY = y - startY;
    final outer = localX == 0 || localX == 6 || localY == 0 || localY == 6;
    final center = localX >= 2 && localX <= 4 && localY >= 2 && localY <= 4;
    return outer || center;
  }

  bool _isFinderGap(int x, int y, int startX, int startY) {
    final insideX = x >= startX + 1 && x < startX + 6;
    final insideY = y >= startY + 1 && y < startY + 6;
    if (!insideX || !insideY) {
      return false;
    }
    final localX = x - startX;
    final localY = y - startY;
    return localX == 1 || localX == 5 || localY == 1 || localY == 5;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

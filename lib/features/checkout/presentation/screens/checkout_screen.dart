import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/auth/presentation/providers/auth_provider.dart';
import 'package:apk_marketplace_tidiart/features/cart/presentation/providers/cart_provider.dart';
import 'package:apk_marketplace_tidiart/shared/models/cart_item_model.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/app_cached_image.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/empty_state.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/luxury_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, this.selectedProductIds});

  final List<String>? selectedProductIds;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool packingKayu = false;
  bool shippingInsurance = true;
  String paymentMethod = 'BCA';
  String selectedAddressId = 'rumah';
  String selectedShippingMethod = 'regular';
  final TextEditingController shippingAddressController =
      TextEditingController();
  final TextEditingController orderNoteController = TextEditingController();
  final Map<String, TextEditingController> _itemNoteControllers = {};

  static const List<_ShippingAddressOption> addressOptions = [
    _ShippingAddressOption(
      id: 'rumah',
      label: 'Rumah',
      address:
          'Jl. Cendana No. 17, Kec. Sukajadi, Kota Bandung, Jawa Barat 40162',
    ),
    _ShippingAddressOption(
      id: 'kantor',
      label: 'Kantor',
      address:
          'Jl. Asia Afrika No. 88, Kec. Sumur Bandung, Kota Bandung, Jawa Barat 40111',
    ),
    _ShippingAddressOption(
      id: 'keluarga',
      label: 'Alamat Keluarga',
      address:
          'Jl. Merdeka No. 10, Kec. Coblong, Kota Bandung, Jawa Barat 40135',
    ),
  ];

  static const List<_ShippingMethodOption> shippingOptions = [
    _ShippingMethodOption(
      id: 'instan',
      title: 'Instan',
      eta: 'Estimasi tiba hari ini (3-6 jam)',
      fee: 45000,
    ),
    _ShippingMethodOption(
      id: 'regular',
      title: 'Regular',
      eta: 'Estimasi tiba 2-4 hari',
      fee: 20000,
    ),
    _ShippingMethodOption(
      id: 'cargo',
      title: 'Cargo',
      eta: 'Estimasi tiba 4-7 hari',
      fee: 35000,
    ),
    _ShippingMethodOption(
      id: 'hemat',
      title: 'Hemat',
      eta: 'Estimasi tiba 5-9 hari',
      fee: 14000,
    ),
  ];

  @override
  void initState() {
    super.initState();
    shippingAddressController.text = addressOptions.first.address;
  }

  @override
  void dispose() {
    shippingAddressController.dispose();
    orderNoteController.dispose();
    for (final controller in _itemNoteControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _itemNoteController(String productId) {
    if (_itemNoteControllers.containsKey(productId)) {
      return _itemNoteControllers[productId]!;
    }
    final controller = TextEditingController();
    _itemNoteControllers[productId] = controller;
    return controller;
  }

  _ShippingMethodOption get selectedShippingOption {
    return shippingOptions.firstWhere(
      (option) => option.id == selectedShippingMethod,
      orElse: () => shippingOptions[1],
    );
  }

  double _estimateDimensionScore(CartItemModel item) {
    final dimensionSpec = item.product.specifications.firstWhere(
      (spec) => spec.toLowerCase().contains('ukuran'),
      orElse: () => '',
    );
    final matches = RegExp(r'(\d+)').allMatches(dimensionSpec);
    if (matches.isNotEmpty) {
      final nums = matches
          .map((m) => int.tryParse(m.group(1) ?? '0') ?? 0)
          .where((n) => n > 0)
          .toList(growable: false);
      if (nums.isNotEmpty) {
        final score = nums.reduce((a, b) => a + b);
        return (score * item.quantity).toDouble();
      }
    }
    return (item.quantity * 30).toDouble();
  }

  double _packingFee(List<CartItemModel> items) {
    if (!packingKayu) {
      return 0;
    }
    final score = items.fold<double>(
      0,
      (total, item) => total + _estimateDimensionScore(item),
    );
    if (score <= 90) {
      return 15000;
    }
    if (score <= 180) {
      return 30000;
    }
    return 50000;
  }

  double _insuranceFee(List<CartItemModel> items) {
    if (!shippingInsurance) {
      return 0;
    }
    final totalQty = items.fold<int>(0, (total, item) => total + item.quantity);
    if (totalQty <= 1) {
      return 10000;
    }
    if (totalQty <= 3) {
      return 15000;
    }
    return 20000;
  }

  Map<String, String> _collectItemNotes(List<CartItemModel> items) {
    final notes = <String, String>{};
    for (final item in items) {
      final note = _itemNoteController(item.product.id).text.trim();
      if (note.isNotEmpty) {
        notes[item.product.id] = note;
      }
    }
    return notes;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authSessionProvider);
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: AppEmptyState(
              title: 'Login Diperlukan',
              message: 'Silakan login terlebih dahulu untuk melanjutkan checkout.',
              actionLabel: 'Login',
              onAction: () => context.push('/login'),
              icon: Icons.lock_outline,
            ),
          ),
        ),
      );
    }

    final cartItems = ref.watch(cartProvider);
    final cartIds = cartItems.map((item) => item.product.id).toSet();
    final selectedIdsFromCart = ref
        .watch(cartSelectionProvider)
        .intersection(cartIds);
    final selectedIdsFromPayload =
        (widget.selectedProductIds ?? const <String>[]).toSet().intersection(
          cartIds,
        );

    // Prioritaskan state centang dari cart agar selalu sinkron dengan UI cart.
    final effectiveSelectedIds = selectedIdsFromCart.isNotEmpty
        ? selectedIdsFromCart
        : selectedIdsFromPayload;

    final items = effectiveSelectedIds.isNotEmpty
        ? cartItems
              .where((item) => effectiveSelectedIds.contains(item.product.id))
              .toList(growable: false)
        : cartItems;
    final subtotal = items.fold<double>(
      0,
      (total, item) => total + item.totalPrice,
    );
    final shippingFee = selectedShippingOption.fee;
    final packingFee = _packingFee(items);
    final insuranceFee = _insuranceFee(items);
    final grandTotal = subtotal + shippingFee + packingFee + insuranceFee;

    if (items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: Center(
          child: AppEmptyState(
            title: 'Produk Belum Dipilih',
            message: 'Pilih produk dari keranjang untuk melanjutkan checkout.',
            actionLabel: 'Kembali ke Keranjang',
            onAction: () => context.go('/home?tab=cart'),
            icon: Icons.shopping_cart_outlined,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            'Alamat Pengiriman',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          LuxuryCard(
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedAddressId,
                  decoration: const InputDecoration(
                    labelText: 'Pilih alamat tersimpan',
                  ),
                  items: addressOptions
                      .map(
                        (address) => DropdownMenuItem<String>(
                          value: address.id,
                          child: Text(address.label),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    final selected = addressOptions.firstWhere(
                      (address) => address.id == value,
                    );
                    setState(() {
                      selectedAddressId = value;
                      shippingAddressController.text = selected.address;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: shippingAddressController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Alamat dikirim ke',
                    hintText: 'Masukkan alamat lengkap penerima',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Produk Dipilih Untuk Checkout',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          _SelectedCheckoutProductsPreview(items: items),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Opsi Pengiriman',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          LuxuryCard(
            child: RadioGroup<String>(
              groupValue: selectedShippingMethod,
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => selectedShippingMethod = value);
              },
              child: Column(
                children: shippingOptions
                    .map(
                      (option) => RadioListTile<String>(
                        value: option.id,
                        title: Text(option.title),
                        subtitle: Text(
                          '${option.eta} - ${formatIdr(option.fee)}',
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Item Pesanan', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          ...items.map(
            (item) => LuxuryCard(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.product.name} x${item.quantity}',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                        Text(
                          formatIdr(item.totalPrice),
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  TextField(
                    controller: _itemNoteController(item.product.id),
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Catatan Produk (opsional)',
                      hintText: 'Contoh: Tambahkan tulisan "From ... To ..."',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Opsi Pesanan', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          LuxuryCard(
            child: Column(
              children: [
                SwitchListTile(
                  value: packingKayu,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Packing Kayu'),
                  subtitle: Text(
                    'Biaya otomatis ${formatIdr(packingFee)} sesuai dimensi produk',
                  ),
                  onChanged: (value) => setState(() => packingKayu = value),
                ),
                SwitchListTile(
                  value: shippingInsurance,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Shipping Insurance'),
                  subtitle: Text(
                    'Biaya otomatis ${formatIdr(insuranceFee)} sesuai kuantitas',
                  ),
                  onChanged: (value) =>
                      setState(() => shippingInsurance = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LuxuryCard(
            child: TextField(
              controller: orderNoteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan Pesanan ke Penjual',
                hintText: 'Contoh: Mohon kirim sebelum tanggal acara',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Metode Pembayaran',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          LuxuryCard(
            child: RadioGroup<String>(
              groupValue: paymentMethod,
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => paymentMethod = value);
              },
              child: const Column(
                children: [
                  RadioListTile<String>(value: 'BCA', title: Text('BCA')),
                  RadioListTile<String>(
                    value: 'Mandiri',
                    title: Text('Mandiri'),
                  ),
                  RadioListTile<String>(value: 'QRIS', title: Text('QRIS')),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          LuxuryCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order Summary',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                _SummaryRow(title: 'Subtotal', value: formatIdr(subtotal)),
                _SummaryRow(
                  title: 'Ongkir (${selectedShippingOption.title})',
                  value: formatIdr(shippingFee),
                ),
                _SummaryRow(
                  title: 'Packing Kayu',
                  value: formatIdr(packingFee),
                ),
                _SummaryRow(
                  title: 'Shipping Insurance',
                  value: formatIdr(insuranceFee),
                ),
                const Divider(height: AppSpacing.lg),
                _SummaryRow(
                  title: 'Grand Total',
                  value: formatIdr(grandTotal),
                  emphasize: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: () {
              final shippingAddress = shippingAddressController.text.trim();
              if (shippingAddress.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Alamat pengiriman wajib diisi.'),
                  ),
                );
                return;
              }

              context.push(
                '/payment-confirmation',
                extra: <String, dynamic>{
                  'paymentMethod': paymentMethod,
                  'totalAmount': grandTotal,
                  'shippingAddress': shippingAddress,
                  'shippingMethod': selectedShippingOption.title,
                  'shippingEta': selectedShippingOption.eta,
                  'shippingFee': shippingFee,
                  'packingFee': packingFee,
                  'insuranceFee': insuranceFee,
                  'orderNote': orderNoteController.text.trim(),
                  'itemNotes': _collectItemNotes(items),
                  'selectedProductIds': items
                      .map((item) => item.product.id)
                      .toList(growable: false),
                },
              );
            },
            icon: const Icon(Icons.lock_outline),
            label: const Text('Konfirmasi Pembayaran'),
          ),
        ],
      ),
    );
  }
}

class _ShippingAddressOption {
  const _ShippingAddressOption({
    required this.id,
    required this.label,
    required this.address,
  });

  final String id;
  final String label;
  final String address;
}

class _ShippingMethodOption {
  const _ShippingMethodOption({
    required this.id,
    required this.title,
    required this.eta,
    required this.fee,
  });

  final String id;
  final String title;
  final String eta;
  final double fee;
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.title,
    required this.value,
    this.emphasize = false,
  });

  final String title;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final style = emphasize
        ? Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.mahoganyRed,
          )
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class _SelectedCheckoutProductsPreview extends StatelessWidget {
  const _SelectedCheckoutProductsPreview({required this.items});

  final List<CartItemModel> items;

  @override
  Widget build(BuildContext context) {
    final totalQuantity = items.fold<int>(
      0,
      (total, item) => total + item.quantity,
    );
    final subtotal = items.fold<double>(
      0,
      (total, item) => total + item.totalPrice,
    );

    return LuxuryCard(
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '$totalQuantity item dipilih',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                formatIdr(subtotal),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppColors.mahoganyRed,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
	                  ClipRRect(
	                    borderRadius: BorderRadius.circular(AppRadius.sm),
	                    child: AppCachedImage(
	                      imageUrl: item.product.imageUrl,
	                      width: 56,
	                      height: 56,
	                      borderRadius: AppRadius.sm,
	                      fit: BoxFit.cover,
	                    ),
	                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.quantity} x ${formatIdr(item.product.price)}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    formatIdr(item.totalPrice),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.mahoganyRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

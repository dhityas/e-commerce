import 'dart:async';
import 'dart:convert';

import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/auth/presentation/providers/auth_provider.dart';
import 'package:apk_marketplace_tidiart/features/cart/presentation/providers/cart_provider.dart';
import 'package:apk_marketplace_tidiart/shared/models/cart_item_model.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/app_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key, this.embedded = false, this.onExploreShop});

  final bool embedded;
  final VoidCallback? onExploreShop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> onRefresh() =>
        ref.read(cartProvider.notifier).reloadFromDatabase();

    void onBackPressed() {
      if (context.canPop()) {
        context.pop();
        return;
      }
      context.go('/home');
    }

    void onExplorePressed() {
      if (embedded && onExploreShop != null) {
        onExploreShop!();
        return;
      }
      context.go('/home?tab=shop');
    }

    void onCheckoutPressed(Set<String> selectedProductIds) {
      unawaited(
        () async {
          final user = ref.read(authSessionProvider);
          if (user == null) {
            final shouldLogin = await showDialog<bool>(
              context: context,
              builder: (dialogContext) {
                return AlertDialog(
                  title: const Text('Login Diperlukan'),
                  content: const Text(
                    'Untuk melakukan checkout, silakan login terlebih dahulu.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      child: const Text('Login'),
                    ),
                  ],
                );
              },
            );
            if (shouldLogin == true && context.mounted) {
              context.push('/login');
            }
            return;
          }

          if (selectedProductIds.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Pilih minimal 1 produk untuk checkout.'),
              ),
            );
            return;
          }

          final selectedIds = selectedProductIds.toList(growable: false);
          final encodedSelected = Uri.encodeComponent(jsonEncode(selectedIds));
          context.push(
            '/checkout?selected=$encodedSelected',
            extra: <String, dynamic>{'selectedProductIds': selectedIds},
          );
        }(),
      );
    }

    final content = _CartBody(
      embedded: embedded,
      onBackPressed: onBackPressed,
      onChatPressed: () => context.push('/chat-dummy', extra: 'Keranjang'),
      onExplorePressed: onExplorePressed,
      onRefreshPressed: onRefresh,
      onCheckoutPressed: onCheckoutPressed,
    );

    if (embedded) {
      return SizedBox.expand(
        child: ColoredBox(color: AppColors.warmWhite, child: content),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: onBackPressed,
          icon: const Icon(Icons.arrow_back),
        ),
        centerTitle: true,
        title: const Text('Keranjang Saya'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => unawaited(onRefresh()),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Chat',
            onPressed: () => context.push('/chat-dummy', extra: 'Keranjang'),
            icon: const Icon(Icons.chat_bubble_outline),
          ),
        ],
      ),
      body: SizedBox.expand(child: content),
    );
  }
}

class _CartBody extends ConsumerWidget {
  const _CartBody({
    required this.embedded,
    required this.onBackPressed,
    required this.onChatPressed,
    required this.onExplorePressed,
    required this.onRefreshPressed,
    required this.onCheckoutPressed,
  });

  final bool embedded;
  final VoidCallback onBackPressed;
  final VoidCallback onChatPressed;
  final VoidCallback onExplorePressed;
  final Future<void> Function() onRefreshPressed;
  final ValueChanged<Set<String>> onCheckoutPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final selectedIds = ref.watch(cartSelectionProvider);
    final selectedItems = ref.watch(selectedCartItemsProvider);
    final selectedTotal = ref.watch(selectedCartTotalProvider);
    final selectedQuantity = ref.watch(selectedCartItemsCountProvider);

    final allTotal = ref.watch(cartTotalProvider);
    final allQuantity = items.fold<int>(0, (sum, item) => sum + item.quantity);

    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width >= 720 ? AppSpacing.lg : AppSpacing.md;

    final isAllSelected =
        items.isNotEmpty && selectedIds.length == items.length;
    final isCheckoutEnabled = selectedItems.isNotEmpty;

    return SizedBox.expand(
      child: Column(
        children: [
          if (embedded)
            _EmbeddedHeader(
              onBackPressed: onBackPressed,
              onChatPressed: onChatPressed,
              onRefreshPressed: onRefreshPressed,
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRefreshPressed,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  AppSpacing.md,
                  horizontalPadding,
                  AppSpacing.md,
                ),
                children: [
                  if (items.isEmpty)
                    _EmptyState(
                      onExplorePressed: onExplorePressed,
                      onRefreshPressed: onRefreshPressed,
                    )
                  else ...[
                    _SummaryCard(totalQuantity: allQuantity, total: allTotal),
                    const SizedBox(height: AppSpacing.sm),
                    _SelectionRow(
                      selectedCount: selectedItems.length,
                      totalCount: items.length,
                      isAllSelected: isAllSelected,
                      onToggleSelectAll: () {
                        final notifier = ref.read(
                          cartSelectionProvider.notifier,
                        );
                        if (isAllSelected) {
                          notifier.clearSelection();
                        } else {
                          notifier.selectAll();
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _CartItemCard(
                          item: item,
                          selected: selectedIds.contains(item.product.id),
                          onSelectedChanged: (_) {
                            ref
                                .read(cartSelectionProvider.notifier)
                                .toggle(item.product.id);
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (items.isNotEmpty)
            _StickyCheckoutBar(
              horizontalPadding: horizontalPadding,
              selectedQuantity: selectedQuantity,
              selectedTotal: selectedTotal,
              checkoutEnabled: isCheckoutEnabled,
              onCheckoutPressed: () => onCheckoutPressed(selectedIds),
            ),
        ],
      ),
    );
  }
}

class _EmbeddedHeader extends StatelessWidget {
  const _EmbeddedHeader({
    required this.onBackPressed,
    required this.onChatPressed,
    required this.onRefreshPressed,
  });

  final VoidCallback onBackPressed;
  final VoidCallback onChatPressed;
  final Future<void> Function() onRefreshPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Kembali',
            onPressed: onBackPressed,
            icon: const Icon(Icons.arrow_back),
          ),
          Expanded(
            child: Text(
              'Keranjang Saya',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: () => unawaited(onRefreshPressed()),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Chat',
            onPressed: onChatPressed,
            icon: const Icon(Icons.chat_bubble_outline),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.onExplorePressed,
    required this.onRefreshPressed,
  });

  final VoidCallback onExplorePressed;
  final Future<void> Function() onRefreshPressed;

  @override
  Widget build(BuildContext context) {
    final minHeight = MediaQuery.sizeOf(context).height * 0.58;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.brassGold.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 40,
                  color: AppColors.mahoganyRed,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Keranjang Masih Kosong',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Tambahkan produk heritage pilihan Anda untuk melanjutkan.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onExplorePressed,
                  child: const Text('Jelajahi Produk'),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              TextButton.icon(
                onPressed: () => unawaited(onRefreshPressed()),
                icon: const Icon(Icons.refresh),
                label: const Text('Muat ulang dari database'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.totalQuantity, required this.total});

  final int totalQuantity;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        gradient: LinearGradient(
          colors: [
            AppColors.brassGold.withValues(alpha: 0.18),
            AppColors.warmWhite,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.brassGold.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.mahoganyRed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$totalQuantity barang di keranjang',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Subtotal semua item ${formatIdr(total)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectionRow extends StatelessWidget {
  const _SelectionRow({
    required this.selectedCount,
    required this.totalCount,
    required this.isAllSelected,
    required this.onToggleSelectAll,
  });

  final int selectedCount;
  final int totalCount;
  final bool isAllSelected;
  final VoidCallback onToggleSelectAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$selectedCount/$totalCount dipilih',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onToggleSelectAll,
          child: Text(isAllSelected ? 'Batalkan Semua' : 'Pilih Semua'),
        ),
      ],
    );
  }
}

class _CartItemCard extends ConsumerWidget {
  const _CartItemCard({
    required this.item,
    required this.selected,
    required this.onSelectedChanged,
  });

  final CartItemModel item;
  final bool selected;
  final ValueChanged<bool> onSelectedChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cartProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: selected ? AppColors.brassGold : AppColors.borderSoft,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.mahoganyRed.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Checkbox(
              value: selected,
              onChanged: (value) => onSelectedChanged(value ?? false),
              activeColor: AppColors.mahoganyRed,
            ),
          ),
          _ProductImage(imageUrl: item.product.imageUrl),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (item.product.subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.product.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                Text(
                  formatIdr(item.product.price),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.mahoganyRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          SizedBox(
            width: 90,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _QuantityControl(
                  quantity: item.quantity,
                  onDecrement: () =>
                      notifier.decrementQuantity(item.product.id),
                  onIncrement: () =>
                      notifier.incrementQuantity(item.product.id),
                ),
                const SizedBox(height: AppSpacing.xs),
                IconButton.filledTonal(
                  tooltip: 'Hapus',
                  onPressed: () => notifier.removeProduct(item.product.id),
                  icon: const Icon(Icons.delete_outline),
                  style: IconButton.styleFrom(
                    foregroundColor: AppColors.mahoganyRed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return AppCachedImage(
      imageUrl: imageUrl,
      width: 84,
      height: 84,
      borderRadius: AppRadius.sm,
      fit: BoxFit.cover,
    );
  }
}

class _QuantityControl extends StatelessWidget {
  const _QuantityControl({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(icon: Icons.remove, onTap: onDecrement),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              '$quantity',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _QtyButton(icon: Icons.add, onTap: onIncrement),
        ],
      ),
    );
  }
}

class _StickyCheckoutBar extends StatelessWidget {
  const _StickyCheckoutBar({
    required this.horizontalPadding,
    required this.selectedQuantity,
    required this.selectedTotal,
    required this.checkoutEnabled,
    required this.onCheckoutPressed,
  });

  final double horizontalPadding;
  final int selectedQuantity;
  final double selectedTotal;
  final bool checkoutEnabled;
  final VoidCallback onCheckoutPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        border: Border(top: BorderSide(color: AppColors.borderSoft)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            AppSpacing.sm,
            horizontalPadding,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$selectedQuantity item dipilih',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatIdr(selectedTotal),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.mahoganyRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 172,
                child: ElevatedButton.icon(
                  onPressed: checkoutEnabled ? onCheckoutPressed : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                    maximumSize: const Size(double.infinity, 52),
                  ),
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('Lanjut Checkout'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        child: Icon(icon, size: 16, color: AppColors.textPrimary),
      ),
    );
  }
}

import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/providers/shop_filter_provider.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/providers/shop_sort_provider.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/widgets/filter_panel.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/widgets/product_card.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/widgets/sort_panel.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/empty_state.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/error_state.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/loading_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilterPanel() async {
    final currentMaterial = ref.read(shopMaterialFilterProvider);
    final currentShape = ref.read(shopShapeFilterProvider);

    final result = await showModalBottomSheet<ShopFilterSelection>(
      context: context,
      backgroundColor: AppColors.warmWhite,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => FilterPanel(
        initialMaterial: currentMaterial,
        initialShape: currentShape,
      ),
    );
    if (result == null || !mounted) {
      return;
    }

    ref.read(shopMaterialFilterProvider.notifier).setFilter(result.material);
    ref.read(shopShapeFilterProvider.notifier).setFilter(result.shape);
  }

  Future<void> _openSortPanel() async {
    final currentSort = ref.read(shopSortProvider);

    final result = await showModalBottomSheet<ShopSortOption>(
      context: context,
      backgroundColor: AppColors.warmWhite,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SortPanel(initialSort: currentSort),
    );
    if (result == null || !mounted) {
      return;
    }
    ref.read(shopSortProvider.notifier).setSort(result);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchController,
                  builder: (context, value, _) {
                    return TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onChanged: (newValue) {
                        ref.read(shopSearchQueryProvider.notifier).state =
                            newValue;
                      },
                      decoration: InputDecoration(
                        hintText: 'Cari produk di Shop...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: value.text.trim().isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  ref
                                          .read(
                                            shopSearchQueryProvider.notifier,
                                          )
                                          .state =
                                      '';
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterActionButton(onPressed: _openFilterPanel),
              _SortActionButton(onPressed: _openSortPanel),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const _FilterSortSummaryBar(),
          const SizedBox(height: AppSpacing.sm),
          const Expanded(child: _ShopProductGrid()),
        ],
      ),
    );
  }
}

class _FilterActionButton extends ConsumerWidget {
  const _FilterActionButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = ref.watch(
      shopIsFilterActiveProvider.select((value) => value),
    );

    return IconButton(
      onPressed: onPressed,
      tooltip: 'Filter',
      icon: _FilterIcon(active: isActive),
    );
  }
}

class _SortActionButton extends ConsumerWidget {
  const _SortActionButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = ref.watch(
      shopIsSortActiveProvider.select((value) => value),
    );

    return IconButton(
      onPressed: onPressed,
      tooltip: 'Sort',
      icon: Icon(
        Icons.arrow_downward_rounded,
        color: isActive ? AppColors.brassGold : null,
      ),
    );
  }
}

class _FilterIcon extends StatelessWidget {
  const _FilterIcon({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(Icons.filter_alt_outlined),
        if (active)
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: AppColors.brassGold,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.2),
              ),
            ),
          ),
      ],
    );
  }
}

class _FilterSortSummaryBar extends ConsumerWidget {
  const _FilterSortSummaryBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final material = ref.watch(shopMaterialFilterProvider);
    final shape = ref.watch(shopShapeFilterProvider);
    final sort = ref.watch(shopSortProvider);

    final filterLabels = <String>[];
    if (material != ShopMaterialFilter.all) {
      filterLabels.add(material.label);
    }
    if (shape != ShopShapeFilter.all) {
      filterLabels.add(shape.label);
    }

    final hasSort = sort != ShopSortOption.related;
    if (filterLabels.isEmpty && !hasSort) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          if (filterLabels.isNotEmpty)
            _SummaryTag(label: 'Filter: ${filterLabels.join(' | ')}'),
          if (hasSort) _SummaryTag(label: 'Sort: ${sort.label}'),
        ],
      ),
    );
  }
}

class _SummaryTag extends StatelessWidget {
  const _SummaryTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white,
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ShopProductGrid extends ConsumerWidget {
  const _ShopProductGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredProductsAsync = ref.watch(filteredProductProvider);

    return filteredProductsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return const AppEmptyState(
            title: 'Produk Tidak Ditemukan',
            message: 'Ubah kata kunci, filter, atau urutan produk.',
            icon: Icons.search_off_outlined,
          );
        }

        return GridView.builder(
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: 0.62,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              product: product,
              onTap: () => context.push('/product/${product.id}'),
            );
          },
        );
      },
      loading: () => const ProductGridSkeleton(itemCount: 6),
      error: (error, stackTrace) => AppErrorState(
        title: 'Shop Belum Bisa Dimuat',
        message: error.toString(),
        onRetry: () => ref.invalidate(filteredProductProvider),
      ),
    );
  }
}

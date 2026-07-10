import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/providers/shop_sort_provider.dart';
import 'package:flutter/material.dart';

class SortPanel extends StatefulWidget {
  const SortPanel({super.key, required this.initialSort});

  final ShopSortOption initialSort;

  @override
  State<SortPanel> createState() => _SortPanelState();
}

class _SortPanelState extends State<SortPanel> {
  late ShopSortOption _selectedSort;

  @override
  void initState() {
    super.initState();
    _selectedSort = widget.initialSort;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Urutkan Produk', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: ShopSortOption.values
                    .map((sort) {
                      final selected = _selectedSort == sort;
                      return ChoiceChip(
                        label: Text(sort.label),
                        selected: selected,
                        selectedColor: AppColors.brassGold.withValues(
                          alpha: 0.18,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.brassGold
                              : AppColors.borderSoft,
                        ),
                        onSelected: (_) => setState(() => _selectedSort = sort),
                      );
                    })
                    .toList(growable: false),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() => _selectedSort = ShopSortOption.related);
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(_selectedSort),
                      child: const Text('Terapkan'),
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

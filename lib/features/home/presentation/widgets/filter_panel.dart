import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/features/home/presentation/providers/shop_filter_provider.dart';
import 'package:flutter/material.dart';

class ShopFilterSelection {
  const ShopFilterSelection({required this.material, required this.shape});

  final ShopMaterialFilter material;
  final ShopShapeFilter shape;
}

class FilterPanel extends StatefulWidget {
  const FilterPanel({
    super.key,
    required this.initialMaterial,
    required this.initialShape,
  });

  final ShopMaterialFilter initialMaterial;
  final ShopShapeFilter initialShape;

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  late ShopMaterialFilter _selectedMaterial;
  late ShopShapeFilter _selectedShape;

  @override
  void initState() {
    super.initState();
    _selectedMaterial = widget.initialMaterial;
    _selectedShape = widget.initialShape;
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
              Text('Filter Produk', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Text('Bahan', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: ShopMaterialFilter.values
                    .map((material) {
                      final selected = _selectedMaterial == material;
                      return ChoiceChip(
                        label: Text(material.label),
                        selected: selected,
                        selectedColor: AppColors.brassGold.withValues(
                          alpha: 0.18,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.brassGold
                              : AppColors.borderSoft,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedMaterial = material),
                      );
                    })
                    .toList(growable: false),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Bentuk', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: ShopShapeFilter.values
                    .map((shape) {
                      final selected = _selectedShape == shape;
                      return ChoiceChip(
                        label: Text(shape.label),
                        selected: selected,
                        selectedColor: AppColors.brassGold.withValues(
                          alpha: 0.18,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.brassGold
                              : AppColors.borderSoft,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedShape = shape),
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
                        setState(() {
                          _selectedMaterial = ShopMaterialFilter.all;
                          _selectedShape = ShopShapeFilter.all;
                        });
                      },
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(
                          ShopFilterSelection(
                            material: _selectedMaterial,
                            shape: _selectedShape,
                          ),
                        );
                      },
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

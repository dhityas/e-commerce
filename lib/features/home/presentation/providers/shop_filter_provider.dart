import 'package:apk_marketplace_tidiart/features/home/presentation/providers/shop_sort_provider.dart';
import 'package:apk_marketplace_tidiart/features/product/presentation/providers/product_provider.dart';
import 'package:apk_marketplace_tidiart/shared/models/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ShopMaterialFilter { all, wood, metal, resin, batik, combination }

extension ShopMaterialFilterLabel on ShopMaterialFilter {
  String get label {
    switch (this) {
      case ShopMaterialFilter.all:
        return 'Semua Bahan';
      case ShopMaterialFilter.wood:
        return 'Kayu';
      case ShopMaterialFilter.metal:
        return 'Logam';
      case ShopMaterialFilter.resin:
        return 'Resin';
      case ShopMaterialFilter.batik:
        return 'Batik';
      case ShopMaterialFilter.combination:
        return 'Kombinasi';
    }
  }
}

enum ShopShapeFilter { all, musicMiniature, wayang, weaponMiniature, plaque }

extension ShopShapeFilterLabel on ShopShapeFilter {
  String get label {
    switch (this) {
      case ShopShapeFilter.all:
        return 'Semua Bentuk';
      case ShopShapeFilter.musicMiniature:
        return 'Miniatur Alat Musik';
      case ShopShapeFilter.wayang:
        return 'Pewayangan';
      case ShopShapeFilter.weaponMiniature:
        return 'Miniatur Senjata';
      case ShopShapeFilter.plaque:
        return 'Plakat';
    }
  }
}

class ShopMaterialFilterNotifier extends Notifier<ShopMaterialFilter> {
  @override
  ShopMaterialFilter build() => ShopMaterialFilter.all;

  void setFilter(ShopMaterialFilter value) {
    state = value;
  }

  void reset() {
    state = ShopMaterialFilter.all;
  }
}

class ShopShapeFilterNotifier extends Notifier<ShopShapeFilter> {
  @override
  ShopShapeFilter build() => ShopShapeFilter.all;

  void setFilter(ShopShapeFilter value) {
    state = value;
  }

  void reset() {
    state = ShopShapeFilter.all;
  }
}

final shopMaterialFilterProvider =
    NotifierProvider<ShopMaterialFilterNotifier, ShopMaterialFilter>(
      ShopMaterialFilterNotifier.new,
    );

final shopShapeFilterProvider =
    NotifierProvider<ShopShapeFilterNotifier, ShopShapeFilter>(
      ShopShapeFilterNotifier.new,
    );

final shopSearchQueryProvider = StateProvider<String>((ref) => '');

final shopIsFilterActiveProvider = Provider<bool>((ref) {
  final material = ref.watch(shopMaterialFilterProvider);
  final shape = ref.watch(shopShapeFilterProvider);
  return material != ShopMaterialFilter.all || shape != ShopShapeFilter.all;
});

final shopIsSortActiveProvider = Provider<bool>((ref) {
  final sort = ref.watch(shopSortProvider);
  return sort != ShopSortOption.related;
});

final filteredProductProvider = Provider<AsyncValue<List<ProductModel>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final material = ref.watch(shopMaterialFilterProvider);
  final shape = ref.watch(shopShapeFilterProvider);
  final sort = ref.watch(shopSortProvider);
  final searchQuery = ref.watch(shopSearchQueryProvider).trim().toLowerCase();

  return productsAsync.whenData((products) {
    final filtered = products
        .where((product) {
          final productMaterial = product.materialGroup.toLowerCase();
          final productShape = product.shapeGroup.toLowerCase();

          final materialMatch = switch (material) {
            ShopMaterialFilter.all => true,
            ShopMaterialFilter.wood => productMaterial == 'kayu',
            ShopMaterialFilter.metal =>
              productMaterial == 'logam' ||
                  product.material.toLowerCase() == 'brass',
            ShopMaterialFilter.resin =>
              productMaterial == 'resin' ||
                  product.material.toLowerCase() == 'resin',
            ShopMaterialFilter.batik =>
              productMaterial == 'batik' ||
                  product.material.toLowerCase() == 'batik',
            ShopMaterialFilter.combination => productMaterial == 'kombinasi',
          };

          final shapeMatch = switch (shape) {
            ShopShapeFilter.all => true,
            ShopShapeFilter.musicMiniature =>
              productShape == 'miniatur alat musik',
            ShopShapeFilter.wayang => productShape == 'pewayangan',
            ShopShapeFilter.weaponMiniature =>
              productShape == 'miniatur senjata',
            ShopShapeFilter.plaque => productShape == 'plakat',
          };

          final searchMatch =
              searchQuery.isEmpty ||
              [
                product.name,
                product.subtitle,
                product.description,
                product.material,
                product.materialGroup,
                product.shapeGroup,
              ].join(' ').toLowerCase().contains(searchQuery);

          return materialMatch && shapeMatch && searchMatch;
        })
        .toList(growable: false);

    final sorted = [...filtered];
    switch (sort) {
      case ShopSortOption.related:
        break;
      case ShopSortOption.lowestPrice:
        sorted.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ShopSortOption.highestPrice:
        sorted.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ShopSortOption.highestRating:
        sorted.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case ShopSortOption.latestRelease:
        sorted.sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
        break;
    }
    return sorted;
  });
});

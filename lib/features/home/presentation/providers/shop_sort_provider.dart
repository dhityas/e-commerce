import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ShopSortOption {
  related,
  lowestPrice,
  highestPrice,
  highestRating,
  latestRelease,
}

extension ShopSortOptionLabel on ShopSortOption {
  String get label {
    switch (this) {
      case ShopSortOption.related:
        return 'Terkait (Default)';
      case ShopSortOption.lowestPrice:
        return 'Harga Terendah';
      case ShopSortOption.highestPrice:
        return 'Harga Tertinggi';
      case ShopSortOption.highestRating:
        return 'Rating Tertinggi';
      case ShopSortOption.latestRelease:
        return 'Terbaru';
    }
  }
}

class ShopSortNotifier extends Notifier<ShopSortOption> {
  @override
  ShopSortOption build() => ShopSortOption.related;

  void setSort(ShopSortOption sort) {
    state = sort;
  }

  void reset() {
    state = ShopSortOption.related;
  }
}

final shopSortProvider = NotifierProvider<ShopSortNotifier, ShopSortOption>(
  ShopSortNotifier.new,
);

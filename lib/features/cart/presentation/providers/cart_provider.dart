import 'dart:async';

import 'package:apk_marketplace_tidiart/features/cart/data/cart_local_db.dart';
import 'package:apk_marketplace_tidiart/shared/models/cart_item_model.dart';
import 'package:apk_marketplace_tidiart/shared/models/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CartNotifier extends Notifier<List<CartItemModel>> {
  static List<CartItemModel> _cache = const [];
  static bool _hydrated = false;
  int _mutationVersion = 0;

  @override
  List<CartItemModel> build() {
    ref.keepAlive();
    if (!_hydrated) {
      _hydrated = true;
      unawaited(reloadFromDatabase());
    }
    return _cache;
  }

  Future<void> reloadFromDatabase() async {
    final versionAtHydrationStart = _mutationVersion;
    try {
      final items = await ref.read(cartLocalDbProvider).loadCartItems();
      // Jangan timpa state baru jika user sudah mutasi cart saat hydration berjalan.
      if (versionAtHydrationStart != _mutationVersion) {
        return;
      }
      state = items;
      _cache = items;
    } catch (_) {
      // Keep state/cache sebelumnya bila pembacaan DB gagal.
    }
  }

  void _commit(List<CartItemModel> nextState) {
    _mutationVersion += 1;
    state = nextState;
    _cache = nextState;
    unawaited(_persist(nextState));
  }

  Future<void> _persist(List<CartItemModel> nextState) async {
    try {
      await ref.read(cartLocalDbProvider).replaceAll(nextState);
    } catch (_) {
      // Tidak mengubah state UI saat persist gagal agar UX tetap responsif.
    }
  }

  void addProduct(ProductModel product) {
    final existingIndex = state.indexWhere(
      (item) => item.product.id == product.id,
    );
    if (existingIndex == -1) {
      _commit([...state, CartItemModel(product: product, quantity: 1)]);
      return;
    }

    final updatedItems = [...state];
    final existingItem = updatedItems[existingIndex];
    updatedItems[existingIndex] = existingItem.copyWith(
      quantity: existingItem.quantity + 1,
    );
    _commit(updatedItems);
  }

  void buyNow(ProductModel product) {
    _commit([CartItemModel(product: product, quantity: 1)]);
  }

  void removeProduct(String productId) {
    _commit(
      state
          .where((item) => item.product.id != productId)
          .toList(growable: false),
    );
  }

  void removeProducts(Set<String> productIds) {
    if (productIds.isEmpty) {
      return;
    }
    _commit(
      state
          .where((item) => !productIds.contains(item.product.id))
          .toList(growable: false),
    );
  }

  void incrementQuantity(String productId) {
    _commit(
      state
          .map((item) {
            if (item.product.id != productId) {
              return item;
            }
            return item.copyWith(quantity: item.quantity + 1);
          })
          .toList(growable: false),
    );
  }

  void decrementQuantity(String productId) {
    _commit(
      state
          .map((item) {
            if (item.product.id != productId) {
              return item;
            }
            return item.copyWith(quantity: item.quantity - 1);
          })
          .where((item) => item.quantity > 0)
          .toList(growable: false),
    );
  }

  void clear() {
    _commit(const []);
  }
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItemModel>>(
  CartNotifier.new,
);

final cartItemsCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (total, item) => total + item.quantity);
});

final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (total, item) => total + item.totalPrice);
});

class CartSelectionNotifier extends StateNotifier<Set<String>> {
  CartSelectionNotifier(this.ref) : super(const <String>{}) {
    ref.listen<List<CartItemModel>>(
      cartProvider,
      (_, items) => _syncWithCart(items),
      fireImmediately: true,
    );
  }

  final Ref ref;

  void _syncWithCart(List<CartItemModel> items) {
    final currentIds = items.map((item) => item.product.id).toSet();
    final preserved = state.where(currentIds.contains).toSet();

    // Jangan otomatis memilih item baru. Checkout harus mengikuti centang user.
    state = preserved.intersection(currentIds);
  }

  void toggle(String productId) {
    final next = {...state};
    if (next.contains(productId)) {
      next.remove(productId);
    } else {
      next.add(productId);
    }
    state = next;
  }

  void selectAll() {
    final allIds = ref
        .read(cartProvider)
        .map((item) => item.product.id)
        .toSet();
    state = allIds;
  }

  void clearSelection() {
    state = const <String>{};
  }
}

final cartSelectionProvider =
    StateNotifierProvider<CartSelectionNotifier, Set<String>>(
      CartSelectionNotifier.new,
    );

final selectedCartItemsProvider = Provider<List<CartItemModel>>((ref) {
  final items = ref.watch(cartProvider);
  final selectedIds = ref.watch(cartSelectionProvider);
  return items
      .where((item) => selectedIds.contains(item.product.id))
      .toList(growable: false);
});

final selectedCartItemsCountProvider = Provider<int>((ref) {
  final items = ref.watch(selectedCartItemsProvider);
  return items.fold(0, (total, item) => total + item.quantity);
});

final selectedCartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(selectedCartItemsProvider);
  return items.fold(0, (total, item) => total + item.totalPrice);
});

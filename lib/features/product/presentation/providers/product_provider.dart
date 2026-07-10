import 'package:apk_marketplace_tidiart/features/product/data/mock_product_repository.dart';
import 'package:apk_marketplace_tidiart/features/product/domain/product_repository.dart';
import 'package:apk_marketplace_tidiart/shared/models/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => MockProductRepository(),
);

final productsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getProducts();
});

final featuredProductsProvider = Provider<AsyncValue<List<ProductModel>>>((
  ref,
) {
  final products = ref.watch(productsProvider);
  return products.whenData((value) => value.take(4).toList(growable: false));
});

final productByIdProvider = FutureProvider.family<ProductModel, String>((
  ref,
  productId,
) async {
  final repository = ref.watch(productRepositoryProvider);
  return repository.getProductById(productId);
});

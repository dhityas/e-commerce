import 'package:apk_marketplace_tidiart/features/product/data/mock_product_data.dart';
import 'package:apk_marketplace_tidiart/features/product/domain/product_repository.dart';
import 'package:apk_marketplace_tidiart/shared/models/product_model.dart';

class MockProductRepository implements ProductRepository {
  @override
  Future<List<ProductModel>> getProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return mockProducts;
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    for (final product in mockProducts) {
      if (product.id == id) {
        return product;
      }
    }
    throw Exception('Produk tidak ditemukan');
  }
}

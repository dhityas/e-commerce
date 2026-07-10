import 'package:apk_marketplace_tidiart/shared/models/product_model.dart';

abstract class ProductRepository {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductById(String id);
}

import 'dart:convert';

import 'package:apk_marketplace_tidiart/core/database/app_database.dart';
import 'package:apk_marketplace_tidiart/shared/models/cart_item_model.dart';
import 'package:apk_marketplace_tidiart/shared/models/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

class CartLocalDb {
  const CartLocalDb(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<CartItemModel>> loadCartItems() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'cart_items',
      columns: ['product_json', 'quantity', 'notes'],
      orderBy: 'updated_at DESC',
    );
    final items = <CartItemModel>[];
    for (final row in rows) {
      try {
        items.add(_mapItem(row));
      } catch (_) {
        // Skip row rusak agar baris lain tetap tampil di cart.
      }
    }
    return items;
  }

  Future<void> replaceAll(List<CartItemModel> items) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.delete('cart_items');
      final now = DateTime.now().toIso8601String();
      for (final item in items) {
        await txn.insert('cart_items', {
          'product_id': item.product.id,
          'product_json': jsonEncode(item.product.toJson()),
          'quantity': item.quantity,
          'notes': item.notes,
          'updated_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<void> clear() async {
    final db = await _appDatabase.database;
    await db.delete('cart_items');
  }

  CartItemModel _mapItem(Map<String, Object?> row) {
    final rawProduct = row['product_json'] as String? ?? '{}';
    final rawDecoded = jsonDecode(rawProduct);
    final productJson = rawDecoded is Map
        ? Map<String, dynamic>.from(rawDecoded)
        : <String, dynamic>{};
    productJson.putIfAbsent('id', () => (row['product_id'] ?? '').toString());
    productJson.putIfAbsent('name', () => 'Produk');
    productJson.putIfAbsent('price', () => 0);
    productJson.putIfAbsent('imageUrl', () => '');
    final product = ProductModel.fromJson(productJson);

    final rawQuantity = row['quantity'];
    final quantity = rawQuantity is int
        ? rawQuantity
        : int.tryParse(rawQuantity?.toString() ?? '') ?? 1;

    return CartItemModel(
      product: product,
      quantity: quantity,
      notes: row['notes'] as String?,
    );
  }
}

final cartLocalDbProvider = Provider<CartLocalDb>((ref) {
  final appDb = ref.watch(appDatabaseProvider);
  return CartLocalDb(appDb);
});

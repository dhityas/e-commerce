import 'dart:convert';

import 'package:apk_marketplace_tidiart/core/database/app_database.dart';
import 'package:apk_marketplace_tidiart/shared/models/cart_item_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

class LocalOrderSummary {
  const LocalOrderSummary({
    required this.id,
    required this.orderCode,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.itemCount,
    required this.shippingMethod,
    required this.deliveredConfirmedAt,
  });

  final int id;
  final String orderCode;
  final double totalAmount;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final int itemCount;
  final String shippingMethod;
  final DateTime? deliveredConfirmedAt;
}

class LocalOrderItemDetail {
  const LocalOrderItemDetail({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.imageUrl,
    required this.subtitle,
    required this.material,
    this.note,
  });

  final String productId;
  final String productName;
  final int quantity;
  final double price;
  final String imageUrl;
  final String subtitle;
  final String material;
  final String? note;
}

class LocalOrderDetail {
  const LocalOrderDetail({
    required this.summary,
    required this.shippingAddress,
    required this.shippingEta,
    required this.shippingFee,
    required this.packingFee,
    required this.insuranceFee,
    required this.orderNote,
    required this.items,
  });

  final LocalOrderSummary summary;
  final String shippingAddress;
  final String shippingEta;
  final double shippingFee;
  final double packingFee;
  final double insuranceFee;
  final String? orderNote;
  final List<LocalOrderItemDetail> items;
}

class OrderLocalDb {
  const OrderLocalDb(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<int> createOrder({
    required List<CartItemModel> items,
    required double totalAmount,
    required String paymentMethod,
    required String shippingAddress,
    required String shippingMethod,
    required String shippingEta,
    required double shippingFee,
    required double packingFee,
    required double insuranceFee,
    String? orderNote,
    Map<String, String>? itemNotes,
  }) async {
    final db = await _appDatabase.database;
    await _ensureOrderStatusSchema(db);
    final now = DateTime.now();
    final orderCode = _generateOrderCode(now);

    return db.transaction<int>((txn) async {
      final orderId = await txn.insert('orders', {
        'order_code': orderCode,
        'total_amount': totalAmount,
        'payment_method': paymentMethod,
        'status': 'packing',
        'created_at': now.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.abort);

      await txn.insert('order_metadata', {
        'order_id': orderId,
        'shipping_address': shippingAddress,
        'shipping_method': shippingMethod,
        'shipping_eta': shippingEta,
        'shipping_fee': shippingFee,
        'packing_fee': packingFee,
        'insurance_fee': insuranceFee,
        'order_note': orderNote,
        'created_at': now.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      for (final item in items) {
        await txn.insert('order_items', {
          'order_id': orderId,
          'product_id': item.product.id,
          'product_json': jsonEncode(item.product.toJson()),
          'quantity': item.quantity,
          'price': item.product.price,
        }, conflictAlgorithm: ConflictAlgorithm.abort);

        final customNote = (itemNotes ?? const {})[item.product.id];
        if (customNote != null && customNote.trim().isNotEmpty) {
          await txn.insert('order_item_notes', {
            'order_id': orderId,
            'product_id': item.product.id,
            'note': customNote.trim(),
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }

      return orderId;
    });
  }

  Future<LocalOrderSummary?> getLatestOrder() async {
    final orders = await getOrders(limit: 1);
    if (orders.isEmpty) {
      return null;
    }
    return orders.first;
  }

  Future<List<LocalOrderSummary>> getOrders({int? limit}) async {
    final db = await _appDatabase.database;
    await _ensureOrderStatusSchema(db);
    await _syncOrderStatuses(db);
    final rows = await db.rawQuery('''
      SELECT
        o.id,
        o.order_code,
        o.total_amount,
        o.payment_method,
        o.status,
        o.created_at,
        COALESCE(SUM(oi.quantity), 0) AS item_count,
        COALESCE(om.shipping_method, 'Regular') AS shipping_method,
        osf.delivered_confirmed_at
      FROM orders o
      LEFT JOIN order_items oi ON oi.order_id = o.id
      LEFT JOIN order_metadata om ON om.order_id = o.id
      LEFT JOIN order_status_flags osf ON osf.order_id = o.id
      GROUP BY o.id
      ORDER BY o.id DESC
      ${limit == null ? '' : 'LIMIT $limit'}
      ''');

    return rows.map(_mapSummary).toList(growable: false);
  }

  Future<LocalOrderDetail?> getOrderDetail(int? orderId) async {
    final db = await _appDatabase.database;
    await _ensureOrderStatusSchema(db);
    await _syncOrderStatuses(db);
    final rows = await db.rawQuery('''
      SELECT
        o.id,
        o.order_code,
        o.total_amount,
        o.payment_method,
        o.status,
        o.created_at,
        COALESCE(SUM(oi.quantity), 0) AS item_count,
        COALESCE(om.shipping_method, 'Regular') AS shipping_method,
        COALESCE(om.shipping_address, '-') AS shipping_address,
        COALESCE(om.shipping_eta, '-') AS shipping_eta,
        COALESCE(om.shipping_fee, 0) AS shipping_fee,
        COALESCE(om.packing_fee, 0) AS packing_fee,
        COALESCE(om.insurance_fee, 0) AS insurance_fee,
        om.order_note AS order_note
      FROM orders o
      LEFT JOIN order_items oi ON oi.order_id = o.id
      LEFT JOIN order_metadata om ON om.order_id = o.id
      ${orderId == null ? '' : 'WHERE o.id = ?'}
      GROUP BY o.id
      ORDER BY o.id DESC
      LIMIT 1
      ''', orderId == null ? null : [orderId]);

    if (rows.isEmpty) {
      return null;
    }

    final row = rows.first;
    final summary = _mapSummary(row);
    final itemsRows = await db.rawQuery(
      '''
      SELECT
        oi.product_id,
        oi.product_json,
        oi.quantity,
        oi.price,
        ion.note
      FROM order_items oi
      LEFT JOIN order_item_notes ion
        ON ion.order_id = oi.order_id
        AND ion.product_id = oi.product_id
      WHERE oi.order_id = ?
      ORDER BY oi.id ASC
      ''',
      [summary.id],
    );

    final items = itemsRows
        .map((itemRow) {
          final productJson =
              jsonDecode(itemRow['product_json'] as String)
                  as Map<String, dynamic>;
          return LocalOrderItemDetail(
            productId: itemRow['product_id'] as String,
            productName: productJson['name'] as String? ?? '-',
            quantity: (itemRow['quantity'] as num?)?.toInt() ?? 1,
            price: (itemRow['price'] as num?)?.toDouble() ?? 0,
            imageUrl: productJson['imageUrl'] as String? ?? '',
            subtitle: productJson['subtitle'] as String? ?? '',
            material: productJson['material'] as String? ?? '',
            note: itemRow['note'] as String?,
          );
        })
        .toList(growable: false);

    return LocalOrderDetail(
      summary: summary,
      shippingAddress: row['shipping_address'] as String? ?? '-',
      shippingEta: row['shipping_eta'] as String? ?? '-',
      shippingFee: (row['shipping_fee'] as num?)?.toDouble() ?? 0,
      packingFee: (row['packing_fee'] as num?)?.toDouble() ?? 0,
      insuranceFee: (row['insurance_fee'] as num?)?.toDouble() ?? 0,
      orderNote: row['order_note'] as String?,
      items: items,
    );
  }

  LocalOrderSummary _mapSummary(Map<String, Object?> row) {
    return LocalOrderSummary(
      id: (row['id'] as num).toInt(),
      orderCode: row['order_code'] as String,
      totalAmount: (row['total_amount'] as num).toDouble(),
      paymentMethod: row['payment_method'] as String,
      status: row['status'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      itemCount: (row['item_count'] as num?)?.toInt() ?? 0,
      shippingMethod: row['shipping_method'] as String? ?? 'Regular',
      deliveredConfirmedAt: _tryParseDate(row['delivered_confirmed_at']),
    );
  }

  Future<bool> confirmOrderDelivered(int orderId) async {
    final db = await _appDatabase.database;
    await _ensureOrderStatusSchema(db);
    await _syncOrderStatuses(db);

    final rows = await db.query(
      'orders',
      columns: ['id', 'created_at'],
      where: 'id = ?',
      whereArgs: [orderId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return false;
    }

    final createdAt = DateTime.parse(rows.first['created_at'] as String);
    final shippedAt = createdAt.add(Duration(days: _shippingLeadDays(orderId)));
    final completionDueAt = shippedAt.add(
      Duration(days: _completionLeadDays(orderId)),
    );
    final now = DateTime.now();
    if (now.isBefore(completionDueAt)) {
      return false;
    }

    await db.transaction((txn) async {
      await txn.insert('order_status_flags', {
        'order_id': orderId,
        'delivered_confirmed_at': now.toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      await txn.update(
        'orders',
        {'status': 'completed'},
        where: 'id = ?',
        whereArgs: [orderId],
      );
    });

    return true;
  }

  Future<void> _syncOrderStatuses(Database db) async {
    await _ensureOrderStatusSchema(db);
    final rows = await db.rawQuery('''
      SELECT
        o.id,
        o.status,
        o.created_at,
        osf.delivered_confirmed_at
      FROM orders o
      LEFT JOIN order_status_flags osf ON osf.order_id = o.id
      ''');
    if (rows.isEmpty) {
      return;
    }

    final now = DateTime.now();
    final batch = db.batch();
    var hasChanges = false;

    for (final row in rows) {
      final orderId = (row['id'] as num).toInt();
      final currentStatus =
          (row['status'] as String?)?.toLowerCase() ?? 'packing';
      final createdAt = DateTime.parse(row['created_at'] as String);
      final deliveredConfirmedAt = _tryParseDate(row['delivered_confirmed_at']);

      final shippedAt = createdAt.add(
        Duration(days: _shippingLeadDays(orderId)),
      );
      final targetStatus = deliveredConfirmedAt != null
          ? 'completed'
          : (now.isBefore(shippedAt) ? 'packing' : 'shipped');

      if (currentStatus == targetStatus) {
        continue;
      }

      hasChanges = true;
      batch.update(
        'orders',
        {'status': targetStatus},
        where: 'id = ?',
        whereArgs: [orderId],
      );
    }

    if (!hasChanges) {
      return;
    }
    await batch.commit(noResult: true);
  }

  int _shippingLeadDays(int orderId) => 1 + (orderId % 3);

  int _completionLeadDays(int orderId) => 2 + (orderId % 3);

  Future<void> _ensureOrderStatusSchema(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS order_status_flags (
        order_id INTEGER PRIMARY KEY,
        delivered_confirmed_at TEXT,
        FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_order_status_flags_order_id ON order_status_flags(order_id)',
    );
  }

  DateTime? _tryParseDate(Object? value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString());
  }

  String _generateOrderCode(DateTime now) {
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    final second = now.second.toString().padLeft(2, '0');
    return 'ORD-${now.year}$month$day-$hour$minute$second';
  }
}

final orderLocalDbProvider = Provider<OrderLocalDb>((ref) {
  final appDb = ref.watch(appDatabaseProvider);
  return OrderLocalDb(appDb);
});

final latestOrderProvider = FutureProvider<LocalOrderSummary?>((ref) async {
  return ref.watch(orderLocalDbProvider).getLatestOrder();
});

final orderListProvider = FutureProvider<List<LocalOrderSummary>>((ref) async {
  return ref.watch(orderLocalDbProvider).getOrders();
});

final orderDetailProvider = FutureProvider.family<LocalOrderDetail?, int?>((
  ref,
  orderId,
) async {
  return ref.watch(orderLocalDbProvider).getOrderDetail(orderId);
});

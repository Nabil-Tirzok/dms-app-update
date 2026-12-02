import 'dart:convert';
import 'dart:math';

import 'package:dms_app/models/catalog_info.dart';
import 'package:dms_app/models/order_info.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/models/product_info.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalPage<T> {
  final List<T> items;
  final int totalCount;

  const LocalPage({required this.items, required this.totalCount});
}

class OfflineOrderDraft {
  final String id;
  final String saleType;
  final String partnerName;
  final String? sellerName;
  final int itemCount;
  final String status;
  final String? lastError;
  final String? serverOrderId;
  final DateTime? syncedAt;
  final int attemptCount;
  final DateTime? lastAttemptAt;
  final DateTime createdAt;
  final Map<String, dynamic> payload;

  const OfflineOrderDraft({
    required this.id,
    required this.saleType,
    required this.partnerName,
    required this.sellerName,
    required this.itemCount,
    required this.status,
    required this.lastError,
    this.serverOrderId,
    this.syncedAt,
    this.attemptCount = 0,
    this.lastAttemptAt,
    required this.createdAt,
    required this.payload,
  });
}

class LocalOrderDatabase {
  LocalOrderDatabase._();

  static final LocalOrderDatabase instance = LocalOrderDatabase._();
  Future<Database>? _database;

  static String scopeFor({required String serverUrl, required String login}) =>
      '${serverUrl.trim().toLowerCase()}::$login';

  Future<Database> get database => _database ??= _openDatabase();

  Future<Database> _openDatabase() async {
    final path = p.join(await getDatabasesPath(), 'dms_local_orders.db');
    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cached_partners (
            server_key TEXT NOT NULL,
            id INTEGER NOT NULL,
            name TEXT,
            shop_name TEXT,
            address TEXT,
            mobile TEXT,
            additional_contact TEXT,
            depot_type TEXT,
            postcode_display TEXT,
            postcode_id INTEGER,
            district_name TEXT,
            total_due_amount REAL,
            last_payment_date TEXT,
            latitude REAL,
            longitude REAL,
            image_url TEXT,
            updated_at TEXT NOT NULL,
            PRIMARY KEY (server_key, id)
          )
        ''');
        await db.execute('''
          CREATE TABLE cached_catalogs (
            server_key TEXT NOT NULL,
            id INTEGER NOT NULL,
            name TEXT NOT NULL,
            display_name TEXT,
            updated_at TEXT NOT NULL,
            PRIMARY KEY (server_key, id)
          )
        ''');
        await db.execute('''
          CREATE TABLE cached_products (
            server_key TEXT NOT NULL,
            partner_scope TEXT NOT NULL,
            id INTEGER NOT NULL,
            category_id INTEGER,
            name TEXT NOT NULL,
            display_name TEXT NOT NULL,
            price REAL NOT NULL,
            discount REAL NOT NULL,
            image_url TEXT NOT NULL,
            stock REAL,
            uom TEXT,
            updated_at TEXT NOT NULL,
            PRIMARY KEY (server_key, partner_scope, id)
          )
        ''');
        await db.execute('''
          CREATE INDEX cached_products_category
          ON cached_products (server_key, partner_scope, category_id)
        ''');
        await db.execute('''
          CREATE TABLE offline_order_drafts (
            id TEXT PRIMARY KEY,
            server_key TEXT NOT NULL,
            sale_type TEXT NOT NULL,
            partner_name TEXT NOT NULL,
            seller_name TEXT,
            item_count INTEGER NOT NULL,
            status TEXT NOT NULL,
            last_error TEXT,
            server_order_id TEXT,
            synced_at TEXT,
            attempt_count INTEGER NOT NULL DEFAULT 0,
            last_attempt_at TEXT,
            payload TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE INDEX offline_order_drafts_status
          ON offline_order_drafts (server_key, status, created_at)
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE offline_order_drafts ADD COLUMN server_order_id TEXT',
          );
          await db.execute(
            'ALTER TABLE offline_order_drafts ADD COLUMN synced_at TEXT',
          );
          await db.execute(
            'ALTER TABLE offline_order_drafts ADD COLUMN attempt_count INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE offline_order_drafts ADD COLUMN last_attempt_at TEXT',
          );
        }
      },
    );
  }

  Future<void> cachePartners(
    String serverKey,
    List<PartnerDetailedInfo> partners,
  ) async {
    final db = await database;
    final batch = db.batch();
    final updatedAt = DateTime.now().toUtc().toIso8601String();

    for (final partner in partners) {
      if (partner.id == null) continue;
      batch.insert('cached_partners', {
        'server_key': serverKey,
        'id': partner.id,
        'name': partner.name,
        'shop_name': partner.shopName,
        'address': partner.address,
        'mobile': partner.mobile,
        'additional_contact': partner.additionalContact,
        'depot_type': partner.depotType,
        'postcode_display': partner.postcodeDisplay,
        'postcode_id': partner.postcodeId,
        'district_name': partner.districtName,
        'total_due_amount': partner.totalDueAmount,
        'last_payment_date': partner.lastPaymentDate?.toIso8601String(),
        'latitude': partner.latitude,
        'longitude': partner.longitude,
        'image_url': partner.imageUrl,
        'updated_at': updatedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<LocalPage<PartnerDetailedInfo>> getPartners({
    required String serverKey,
    required int offset,
    required int limit,
    String? name,
    String? appRole,
    bool? isDue,
    bool? withMechanic,
  }) async {
    final db = await database;
    final clauses = <String>['server_key = ?'];
    final args = <Object?>[serverKey];
    if (name != null && name.trim().isNotEmpty) {
      clauses.add('(name LIKE ? OR shop_name LIKE ?)');
      args
        ..add('%${name.trim()}%')
        ..add('%${name.trim()}%');
    }
    if (appRole != null && appRole.isNotEmpty) {
      clauses.add('LOWER(depot_type) = LOWER(?)');
      args.add(appRole);
    }
    if (isDue == true) {
      clauses.add('COALESCE(total_due_amount, 0) > 0');
    }
    if (withMechanic == false) {
      clauses.add("LOWER(COALESCE(depot_type, '')) != 'mechanic'");
    }
    final where = clauses.join(' AND ');

    final countResult = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM cached_partners WHERE $where',
      args,
    );
    final rows = await db.query(
      'cached_partners',
      where: where,
      whereArgs: args,
      orderBy: 'COALESCE(shop_name, name) COLLATE NOCASE',
      limit: limit,
      offset: offset,
    );

    return LocalPage(
      items: rows.map(_partnerFromRow).toList(),
      totalCount: Sqflite.firstIntValue(countResult) ?? 0,
    );
  }

  PartnerDetailedInfo _partnerFromRow(Map<String, Object?> row) {
    return PartnerDetailedInfo(
      id: row['id'] as int,
      name: row['name'] as String?,
      shopName: row['shop_name'] as String?,
      address: row['address'] as String?,
      mobile: row['mobile'] as String?,
      additionalContact: row['additional_contact'] as String?,
      depotType: row['depot_type'] as String?,
      postcodeDisplay: row['postcode_display'] as String?,
      postcodeId: row['postcode_id'] as int?,
      districtName: row['district_name'] as String?,
      totalDueAmount: (row['total_due_amount'] as num?)?.toDouble(),
      lastPaymentDate: DateTime.tryParse(
        row['last_payment_date'] as String? ?? '',
      ),
      latitude: (row['latitude'] as num?)?.toDouble(),
      longitude: (row['longitude'] as num?)?.toDouble(),
      imageUrl: row['image_url'] as String?,
    );
  }

  Future<void> cacheCatalogs(
    String serverKey,
    List<CatalogInfo> catalogs,
  ) async {
    final db = await database;
    final batch = db.batch();
    final updatedAt = DateTime.now().toUtc().toIso8601String();

    for (final catalog in catalogs) {
      batch.insert('cached_catalogs', {
        'server_key': serverKey,
        'id': catalog.id,
        'name': catalog.name,
        'display_name': catalog.displayName,
        'updated_at': updatedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<List<CatalogInfo>> getCatalogs(String serverKey) async {
    final db = await database;
    final rows = await db.query(
      'cached_catalogs',
      where: 'server_key = ?',
      whereArgs: [serverKey],
      orderBy: 'name COLLATE NOCASE',
    );
    return rows
        .map(
          (row) => CatalogInfo(
            id: row['id'] as int,
            name: row['name'] as String,
            displayName: row['display_name'] as String?,
          ),
        )
        .toList();
  }

  Future<void> updateOrderDraftStatus({
    required String id,
    required String status,
    String? error,
    String? serverOrderId,
    DateTime? syncedAt,
    String? expectedStatus,
  }) async {
    final db = await database;
    await db.update(
      'offline_order_drafts',
      {
        'status': status,
        'last_error': error,
        'server_order_id': serverOrderId,
        'synced_at': syncedAt?.toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: expectedStatus == null ? 'id = ?' : 'id = ? AND status = ?',
      whereArgs: expectedStatus == null ? [id] : [id, expectedStatus],
    );
  }

  Future<bool> claimOrderDraftForSync(String id) async {
    final db = await database;
    final now = DateTime.now().toUtc().toIso8601String();
    final changedRows = await db.rawUpdate(
      '''
      UPDATE offline_order_drafts
      SET status = 'syncing',
          attempt_count = attempt_count + 1,
          last_attempt_at = ?,
          last_error = NULL,
          updated_at = ?
      WHERE id = ? AND status IN ('pending_sync', 'failed')
      ''',
      [now, now, id],
    );
    return changedRows == 1;
  }

  Future<int> markInterruptedOrderDraftsForReview({
    required String serverKey,
    required Set<String> activeDraftIds,
  }) async {
    final db = await database;
    final activeIds = activeDraftIds.toList();
    final activeFilter = activeIds.isEmpty
        ? ''
        : ' AND id NOT IN (${List.filled(activeIds.length, '?').join(',')})';
    return db.update(
      'offline_order_drafts',
      {
        'status': 'needs_review',
        'last_error':
            'A previous sync was interrupted. Verify the order on the server before retrying.',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      where: "server_key = ? AND status = 'syncing'$activeFilter",
      whereArgs: [serverKey, ...activeIds],
    );
  }

  Future<List<OfflineOrderDraft>> getOrderDraftsToSync(String serverKey) async {
    final db = await database;
    final rows = await db.query(
      'offline_order_drafts',
      where: "server_key = ? AND status IN ('pending_sync', 'failed')",
      whereArgs: [serverKey],
      orderBy: 'created_at ASC',
    );
    return rows.map(_offlineOrderDraftFromRow).toList();
  }

  Future<void> cacheProducts({
    required String serverKey,
    required int? partnerId,
    required int? categoryId,
    required List<ProductInfo> products,
  }) async {
    final db = await database;
    final batch = db.batch();
    final updatedAt = DateTime.now().toUtc().toIso8601String();

    for (final product in products) {
      batch.insert('cached_products', {
        'server_key': serverKey,
        'partner_scope': partnerId?.toString() ?? '',
        'id': product.id,
        'category_id': categoryId,
        'name': product.name,
        'display_name': product.displayName,
        'price': product.price,
        'discount': product.discount,
        'image_url': product.imageUrl,
        'stock': product.stock,
        'uom': product.uom,
        'updated_at': updatedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  Future<LocalPage<ProductInfo>> getProducts({
    required String serverKey,
    required int? partnerId,
    required int? categoryId,
    required int offset,
    required int limit,
  }) async {
    final db = await database;
    final clauses = <String>['server_key = ?', 'partner_scope = ?'];
    final args = <Object?>[serverKey, partnerId?.toString() ?? ''];
    if (categoryId != null) {
      clauses.add('category_id = ?');
      args.add(categoryId);
    }
    final where = clauses.join(' AND ');
    final countResult = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM cached_products WHERE $where',
      args,
    );
    final rows = await db.query(
      'cached_products',
      where: where,
      whereArgs: args,
      orderBy: 'name COLLATE NOCASE',
      limit: limit,
      offset: offset,
    );

    return LocalPage(
      items: rows.map(_productFromRow).toList(),
      totalCount: Sqflite.firstIntValue(countResult) ?? 0,
    );
  }

  ProductInfo _productFromRow(Map<String, Object?> row) {
    return ProductInfo(
      id: row['id'] as int,
      name: row['name'] as String,
      displayName: row['display_name'] as String,
      price: (row['price'] as num).toDouble(),
      retailerPrice: null,
      discount: (row['discount'] as num).toDouble(),
      imageUrl: row['image_url'] as String,
      stock: (row['stock'] as num?)?.toDouble(),
      uom: row['uom'] as String?,
    );
  }

  Future<String> saveOrderDraft({
    required String serverKey,
    required OrderInfo order,
    String status = 'pending_sync',
  }) async {
    final db = await database;
    final now = DateTime.now().toUtc();
    final id =
        '${now.microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';
    final payload = {
      'partnerId': order.partnerId,
      'partner': order.partner,
      'shopName': order.shopName,
      'areaId': order.areaId,
      'areaName': order.areaName,
      'address': order.address,
      'districtName': order.districtName,
      'phone': order.phone,
      'partnerRole': order.partnerRole?.value,
      'paymentType': order.paymentType,
      'deliveryDate': order.deliveryDate?.toIso8601String(),
      'saleType': order.saleType?.name,
      'sellerPartner': order.sellerPartner,
      'sellerPartnerId': order.sellerPartnerId,
      'sellerShopName': order.sellerShopName,
      'sellerAreaId': order.sellerAreaId,
      'sellerAreaName': order.sellerAreaName,
      'sellerAddress': order.sellerAddress,
      'sellerDistrictName': order.sellerDistrictName,
      'sellerPhone': order.sellerPhone,
      'sellerPartnerRole': order.sellerPartnerRole?.value,
      'totalOrderAmount': order.totalOrderAmount,
      'totalDiscount': order.totalDiscount,
      'products': order.products.values
          .where((product) => product.orderAmount > 0)
          .map(
            (product) => {
              'id': product.id,
              'name': product.name,
              'displayName': product.displayName,
              'price': product.price,
              'retailerPrice': product.retailerPrice,
              'discount': product.discount,
              'imageUrl': product.imageUrl,
              'stock': product.stock,
              'uom': product.uom,
              'orderAmount': product.orderAmount,
            },
          )
          .toList(),
    };

    await db.insert('offline_order_drafts', {
      'id': id,
      'server_key': serverKey,
      'sale_type': order.saleType?.name ?? SaleType.primary.name,
      'partner_name': order.shopName ?? order.partner ?? '',
      'seller_name': order.sellerShopName ?? order.sellerPartner,
      'item_count': order.products.values
          .where((product) => product.orderAmount > 0)
          .length,
      'status': status,
      'payload': jsonEncode(payload),
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    });

    return id;
  }

  Future<List<OfflineOrderDraft>> getOrderDrafts(String serverKey) async {
    final db = await database;
    final rows = await db.query(
      'offline_order_drafts',
      where: 'server_key = ?',
      whereArgs: [serverKey],
      orderBy: 'created_at DESC',
    );
    return rows.map(_offlineOrderDraftFromRow).toList();
  }

  OfflineOrderDraft _offlineOrderDraftFromRow(Map<String, Object?> row) {
    return OfflineOrderDraft(
      id: row['id'] as String,
      saleType: row['sale_type'] as String,
      partnerName: row['partner_name'] as String,
      sellerName: row['seller_name'] as String?,
      itemCount: row['item_count'] as int,
      status: row['status'] as String,
      lastError: row['last_error'] as String?,
      serverOrderId: row['server_order_id'] as String?,
      syncedAt: DateTime.tryParse(row['synced_at'] as String? ?? ''),
      attemptCount: row['attempt_count'] as int? ?? 0,
      lastAttemptAt: DateTime.tryParse(row['last_attempt_at'] as String? ?? ''),
      createdAt: DateTime.parse(row['created_at'] as String),
      payload: jsonDecode(row['payload'] as String) as Map<String, dynamic>,
    );
  }

  Future<void> deleteOrderDraft(String id) async {
    final db = await database;
    await db.delete('offline_order_drafts', where: 'id = ?', whereArgs: [id]);
  }
}

import 'package:dms_app/database/local_order_database.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/order_info.dart';
import 'package:dms_app/models/product_info.dart';
import 'package:dms_app/repositories/product_repo.dart';
import 'package:flutter/foundation.dart';

class OfflineOrderSyncResult {
  final int synced;
  final int failed;
  final int needsReview;
  final int skipped;
  final bool stoppedForUncertainResult;

  const OfflineOrderSyncResult({
    required this.synced,
    required this.failed,
    required this.needsReview,
    required this.skipped,
    required this.stoppedForUncertainResult,
  });

  int get attempted => synced + failed + needsReview;
}

class OfflineOrderSyncRepo {
  static final Set<String> _activeDraftIds = {};

  final LocalOrderDatabase database;
  final ProductRepo productRepo;

  OfflineOrderSyncRepo({LocalOrderDatabase? database, ProductRepo? productRepo})
    : database = database ?? LocalOrderDatabase.instance,
      productRepo = productRepo ?? ProductRepo();

  Future<OfflineOrderSyncResult> syncPendingOrders({
    required String serverKey,
    required String token,
  }) async {
    final interruptedCount = await database.markInterruptedOrderDraftsForReview(
      serverKey: serverKey,
      activeDraftIds: _activeDraftIds,
    );
    final candidates = await database.getOrderDraftsToSync(serverKey);
    var synced = 0;
    var failed = 0;
    var needsReview = interruptedCount;
    var skipped = 0;
    var stoppedForUncertainResult = false;

    for (final draft in candidates) {
      _activeDraftIds.add(draft.id);
      late final bool claimed;
      try {
        claimed = await database.claimOrderDraftForSync(draft.id);
      } catch (_) {
        _activeDraftIds.remove(draft.id);
        rethrow;
      }
      if (!claimed) {
        _activeDraftIds.remove(draft.id);
        skipped++;
        continue;
      }

      try {
        late final OrderInfo order;
        try {
          order = _orderFromPayload(draft.payload);
        } on FormatException catch (error) {
          await database.updateOrderDraftStatus(
            id: draft.id,
            status: 'failed',
            error: error.message.toString(),
            expectedStatus: 'syncing',
          );
          failed++;
          continue;
        } on TypeError {
          await database.updateOrderDraftStatus(
            id: draft.id,
            status: 'failed',
            error: 'The saved order data has an invalid format.',
            expectedStatus: 'syncing',
          );
          failed++;
          continue;
        }

        try {
          final result = await productRepo.createOrder(
            token: token,
            orderInfo: order,
          );

          if (result.isSuccess && result.data != null) {
            await database.updateOrderDraftStatus(
              id: draft.id,
              status: 'synced',
              serverOrderId: result.data?.orderId,
              syncedAt: DateTime.now().toUtc(),
              expectedStatus: 'syncing',
            );
            synced++;
            continue;
          }

          final error =
              result.errorMessage ??
              (result.isSuccess
                  ? 'The server response did not contain order details. Verify whether the order was created.'
                  : 'The server rejected the order.');
          final statusCode = result.statusCode;
          final definitelyRejected =
              statusCode != null && statusCode >= 400 && statusCode < 500;
          if (!definitelyRejected) {
            await database.updateOrderDraftStatus(
              id: draft.id,
              status: 'needs_review',
              error: error,
              expectedStatus: 'syncing',
            );
            needsReview++;
            stoppedForUncertainResult = true;
            break;
          }

          await database.updateOrderDraftStatus(
            id: draft.id,
            status: 'failed',
            error: error,
            expectedStatus: 'syncing',
          );
          failed++;
        } catch (error, stackTrace) {
          debugPrint('Offline order sync failed for ${draft.id}: $error');
          debugPrintStack(stackTrace: stackTrace);
          await database.updateOrderDraftStatus(
            id: draft.id,
            status: 'needs_review',
            error: 'The result is uncertain: $error',
            expectedStatus: 'syncing',
          );
          needsReview++;
          stoppedForUncertainResult = true;
          break;
        }
      } finally {
        _activeDraftIds.remove(draft.id);
      }
    }

    return OfflineOrderSyncResult(
      synced: synced,
      failed: failed,
      needsReview: needsReview,
      skipped: skipped,
      stoppedForUncertainResult: stoppedForUncertainResult,
    );
  }

  OrderInfo _orderFromPayload(Map<String, dynamic> payload) {
    final saleTypeValue = _requiredString(payload, 'saleType');
    final saleType = SaleType.values
        .where((type) => type.name == saleTypeValue)
        .firstOrNull;
    if (saleType == null) {
      throw FormatException('Unknown sale type: $saleTypeValue');
    }

    final partnerId = _requiredInt(payload, 'partnerId');
    final sellerPartnerId = _optionalInt(payload['sellerPartnerId']);
    if (saleType == SaleType.secondary && sellerPartnerId == null) {
      throw const FormatException(
        'The secondary order is missing its dealer ID.',
      );
    }

    final rawProducts = payload['products'];
    if (rawProducts is! List || rawProducts.isEmpty) {
      throw const FormatException('The draft has no order products.');
    }

    final products = <int, ProductInfo>{};
    for (final rawProduct in rawProducts) {
      if (rawProduct is! Map) {
        throw const FormatException('A saved product entry is invalid.');
      }
      final product = Map<String, dynamic>.from(rawProduct);
      final id = _requiredInt(product, 'id');
      final quantity = _requiredInt(product, 'orderAmount');
      if (quantity <= 0) {
        throw const FormatException(
          'Each order product must have a positive quantity.',
        );
      }

      final name = _requiredString(product, 'name');
      final price = _requiredDouble(product, 'price');
      products[id] = ProductInfo(
        id: id,
        name: name,
        displayName: _optionalString(product['displayName']) ?? name,
        price: price,
        retailerPrice: _optionalDouble(product['retailerPrice']),
        discount: _optionalDouble(product['discount']) ?? 0,
        imageUrl: _optionalString(product['imageUrl']) ?? '',
        stock: _optionalDouble(product['stock']),
        uom: _optionalString(product['uom']),
        orderAmount: quantity,
      );
    }

    final paymentType = _optionalString(payload['paymentType']);
    final deliveryDateText = _optionalString(payload['deliveryDate']);
    final deliveryDate = deliveryDateText == null
        ? null
        : DateTime.tryParse(deliveryDateText);
    if (deliveryDateText != null && deliveryDate == null) {
      throw const FormatException('The saved delivery date is invalid.');
    }

    return OrderInfo(
      partnerId: partnerId,
      partner: _optionalString(payload['partner']),
      shopName: _optionalString(payload['shopName']),
      areaId: _optionalInt(payload['areaId']),
      areaName: _optionalString(payload['areaName']),
      address: _optionalString(payload['address']),
      districtName: _optionalString(payload['districtName']),
      phone: _optionalString(payload['phone']),
      partnerRole: UserRole.fromValue(_optionalString(payload['partnerRole'])),
      paymentType: paymentType,
      deliveryDate: deliveryDate,
      saleType: saleType,
      sellerPartner: _optionalString(payload['sellerPartner']),
      sellerPartnerId: sellerPartnerId,
      sellerShopName: _optionalString(payload['sellerShopName']),
      sellerAreaId: _optionalInt(payload['sellerAreaId']),
      sellerAreaName: _optionalString(payload['sellerAreaName']),
      sellerAddress: _optionalString(payload['sellerAddress']),
      sellerDistrictName: _optionalString(payload['sellerDistrictName']),
      sellerPhone: _optionalString(payload['sellerPhone']),
      sellerPartnerRole: UserRole.fromValue(
        _optionalString(payload['sellerPartnerRole']),
      ),
      products: products,
      totalOrderAmount: _optionalDouble(payload['totalOrderAmount']) ?? 0,
      totalDiscount: _optionalDouble(payload['totalDiscount']) ?? 0,
    );
  }

  String _requiredString(Map<String, dynamic> values, String key) {
    final value = _optionalString(values[key]);
    if (value == null) throw FormatException('Missing required field: $key.');
    return value;
  }

  String? _optionalString(Object? value) {
    if (value == null) return null;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? null : trimmed;
    }
    throw const FormatException('A saved text value has an invalid type.');
  }

  int _requiredInt(Map<String, dynamic> values, String key) {
    final value = _optionalInt(values[key]);
    if (value == null) throw FormatException('Missing or invalid field: $key.');
    return value;
  }

  int? _optionalInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    if (value is String) return int.tryParse(value);
    throw const FormatException('A saved integer value has an invalid type.');
  }

  double _requiredDouble(Map<String, dynamic> values, String key) {
    final value = _optionalDouble(values[key]);
    if (value == null) throw FormatException('Missing or invalid field: $key.');
    return value;
  }

  double? _optionalDouble(Object? value) {
    if (value == null) return null;
    if (value is num && value.isFinite) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null && parsed.isFinite) return parsed;
    }
    throw const FormatException('A saved number has an invalid type.');
  }
}

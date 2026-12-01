import 'package:dms_app/database/local_order_database.dart';
import 'package:dms_app/models/catalog_info.dart';
import 'package:dms_app/models/order_info.dart';
import 'package:dms_app/models/product_info.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/repositories/catalog_repo.dart';
import 'package:dms_app/repositories/product_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final catalogsRepositoryProvider = Provider((ref) => CatalogRepo());
final productRepositoryProvider = Provider((ref) => ProductRepo());

final primarySaleCartProvider =
    StateNotifierProvider<OrderCartNotifier, OrderInfo>(
      (ref) => OrderCartNotifier(),
    );

final catalogsProvider = FutureProvider.autoDispose<List<CatalogInfo>>((
  ref,
) async {
  final repo = ref.read(catalogsRepositoryProvider);
  final authInfo = ref.watch(authProvider);
  final serverInfo = ref.watch(serverProvider);

  return repo.fetchCatalogs(
    authInfo.token,
    cacheScope: LocalOrderDatabase.scopeFor(
      serverUrl: serverInfo.baseUrl,
      login: authInfo.login,
    ),
    preferCache: serverInfo.status != ServerStatus.connected,
  );
});

final productsProvider = StateNotifierProvider.family
    .autoDispose<
      PaginatedListNotifier<ProductInfo>,
      PaginatedListState<ProductInfo>,
      ({int? categoryId, int? partnerId})
    >((ref, params) {
      final repo = ref.read(productRepositoryProvider);
      final authInfo = ref.watch(authProvider);
      final serverInfo = ref.watch(serverProvider);
      final cacheScope = LocalOrderDatabase.scopeFor(
        serverUrl: serverInfo.baseUrl,
        login: authInfo.login,
      );

      return PaginatedListNotifier<ProductInfo>(
        limit: 10,
        fetchPage: (offset, limit) async {
          try {
            return await repo.fetchProducts(
              token: authInfo.token,
              categoryId: params.categoryId,
              partnerId: params.partnerId,
              offset: offset,
              limit: limit,
              cacheScope: cacheScope,
              preferCache: serverInfo.status != ServerStatus.connected,
            );
          } catch (e, stackTrace) {
            debugPrint('Error fetching products: $e\n$stackTrace');
            rethrow;
          }
        },
      );
    });

class OrderCartNotifier extends StateNotifier<OrderInfo> {
  OrderCartNotifier() : super(OrderInfo(products: {}, totalOrderAmount: 0.0));

  void setPartner({
    int? partnerId,
    String? partner,
    String? areaName,
    String? shopName,
    String? address,
    String? phone,
    String? partnerRole,
    int? areaId,
    String? districtName,
    SaleType? saleType,
  }) {
    state = state.copyWith(
      partnerId: partnerId,
      partner: partner,
      areaName: areaName,
      shopName: shopName,
      address: address,
      phone: phone,
      partnerRole: partnerRole,
      areaId: areaId,
      districtName: districtName,
      saleType: saleType,
    );
  }

  void setSellerPartner({
    int? partnerId,
    String? partner,
    String? areaName,
    String? shopName,
    String? address,
    String? phone,
    String? partnerRole,
    int? areaId,
    String? districtName,
    SaleType? saleType,
  }) {
    state = state.copyWith(
      sellerPartnerId: partnerId,
      sellerPartner: partner,
      sellerAreaName: areaName,
      sellerShopName: shopName,
      sellerAddress: address,
      sellerPhone: phone,
      sellerPartnerRole: partnerRole,
      sellerAreaId: areaId,
      sellerDistrictName: districtName,
      saleType: saleType,
    );
  }

  void clearPartner() {
    state = state.copyWith(
      partner: null,
      partnerId: null,
      areaName: null,
      shopName: null,
      address: null,
      phone: null,
      partnerRole: null,
      areaId: null,
      districtName: null,
      saleType: null,
    );
  }

  void clearSellerPartner() {
    state = state.copyWith(
      sellerPartner: null,
      sellerPartnerId: null,
      sellerShopName: null,
      sellerAreaId: null,
      sellerAreaName: null,
      sellerAddress: null,
      sellerDistrictName: null,
      sellerPhone: null,
      sellerPartnerRole: null,
    );
  }

  void setOrderDetails({String? paymentType, DateTime? deliveryDate}) {
    state = state.copyWith(
      paymentType: paymentType,
      deliveryDate: deliveryDate,
    );
  }

  double _totalCalculate(Map<int, ProductInfo> products) {
    return products.values.fold<double>(
      0.0,
      (double sum, ProductInfo p) =>
          sum + ((p.retailerPrice ?? p.price) * p.orderAmount),
    );
  }

  void updateProduct(int productId, ProductInfo product) {
    final newProducts = Map<int, ProductInfo>.from(state.products);
    if (product.orderAmount == 0 && product.retailerPrice == null) {
      newProducts.remove(productId);
    } else {
      newProducts[productId] = product;
    }

    final total = _totalCalculate(newProducts);

    state = state.copyWith(products: newProducts, totalOrderAmount: total);
  }

  void removeProduct(int productId) {
    final newProducts = Map<int, ProductInfo>.from(state.products);
    newProducts.remove(productId);

    final total = _totalCalculate(newProducts);

    state = state.copyWith(products: newProducts, totalOrderAmount: total);
  }

  void cartOverviewCalc() {
    final totalDiscount = state.products.values.fold(0.0, (
      double sum,
      ProductInfo p,
    ) {
      return sum + (p.discount * p.orderAmount * (p.retailerPrice ?? p.price));
    });
    state = state.copyWith(totalDiscount: totalDiscount / 100);
  }

  void clear() {
    state = OrderInfo(products: {}, totalOrderAmount: 0.0);
  }

  void clearSecondaryCart() {
    state = state.copyWith(products: {}, totalOrderAmount: 0.0);
  }
}

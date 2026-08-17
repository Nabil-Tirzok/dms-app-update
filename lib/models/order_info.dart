import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/product_info.dart';

enum SaleType { primary, secondary }

class OrderInfo {
  static const _sentinel = Object();

  String? partner;
  int? partnerId;
  String? shopName;
  int? areaId;
  String? areaName;
  String? address;
  String? districtName;
  String? phone;
  UserRole? partnerRole;
  Map<int, ProductInfo> products;
  double? totalOrderAmount;
  double? totalDiscount;
  String? paymentType;
  DateTime? deliveryDate;
  SaleType? saleType;
  String? sellerPartner;
  int? sellerPartnerId;
  String? sellerShopName;
  int? sellerAreaId;
  String? sellerAreaName;
  String? sellerAddress;
  String? sellerDistrictName;
  String? sellerPhone;
  UserRole? sellerPartnerRole;

  OrderInfo({
    this.partner,
    this.areaId,
    this.products = const {},
    this.partnerId,
    this.areaName,
    this.shopName,
    this.address,
    this.districtName,
    this.phone,
    this.partnerRole,
    this.totalOrderAmount = 0.0,
    this.totalDiscount = 0.0,
    this.paymentType,
    this.deliveryDate,
    this.saleType,
    this.sellerPartner,
    this.sellerPartnerId,
    this.sellerShopName,
    this.sellerAreaId,
    this.sellerAreaName,
    this.sellerAddress,
    this.sellerDistrictName,
    this.sellerPhone,
    this.sellerPartnerRole,
  });

  OrderInfo copyWith({
    Object? partner = _sentinel,
    Object? partnerId = _sentinel,
    Object? areaId = _sentinel,
    Object? areaName = _sentinel,
    Object? shopName = _sentinel,
    Object? address = _sentinel,
    Object? districtName = _sentinel,
    Object? phone = _sentinel,
    Object? partnerRole = _sentinel,
    Map<int, ProductInfo>? products,
    int? categoryId,
    double? totalOrderAmount,
    double? totalDiscount,
    String? paymentType,
    DateTime? deliveryDate,
    SaleType? saleType,
    Object? sellerPartner = _sentinel,
    Object? sellerPartnerId = _sentinel,
    Object? sellerShopName = _sentinel,
    Object? sellerAreaId = _sentinel,
    Object? sellerAreaName = _sentinel,
    Object? sellerAddress = _sentinel,
    Object? sellerDistrictName = _sentinel,
    Object? sellerPhone = _sentinel,
    Object? sellerPartnerRole = _sentinel,
  }) {
    return OrderInfo(
      partner: identical(partner, _sentinel)
          ? this.partner
          : partner as String?,
      partnerId: identical(partnerId, _sentinel)
          ? this.partnerId
          : partnerId as int?,
      areaName: identical(areaName, _sentinel)
          ? this.areaName
          : areaName as String?,
      areaId: identical(areaId, _sentinel) ? this.areaId : areaId as int?,
      products: products ?? this.products,
      totalOrderAmount: totalOrderAmount ?? this.totalOrderAmount,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      shopName: identical(shopName, _sentinel)
          ? this.shopName
          : shopName as String?,
      address: identical(address, _sentinel)
          ? this.address
          : address as String?,
      phone: identical(phone, _sentinel) ? this.phone : phone as String?,
      partnerRole: identical(partnerRole, _sentinel)
          ? this.partnerRole
          : UserRole.fromValue(partnerRole as String?),

      districtName: identical(districtName, _sentinel)
          ? this.districtName
          : districtName as String?,
      paymentType: paymentType ?? this.paymentType,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      saleType: saleType ?? this.saleType,
      sellerPartner: identical(sellerPartner, _sentinel)
          ? this.sellerPartner
          : sellerPartner as String?,
      sellerPartnerId: identical(sellerPartnerId, _sentinel)
          ? this.sellerPartnerId
          : sellerPartnerId as int?,
      sellerShopName: identical(sellerShopName, _sentinel)
          ? this.sellerShopName
          : sellerShopName as String?,
      sellerAreaId: identical(sellerAreaId, _sentinel)
          ? this.sellerAreaId
          : sellerAreaId as int?,
      sellerAreaName: identical(sellerAreaName, _sentinel)
          ? this.sellerAreaName
          : sellerAreaName as String?,
      sellerAddress: identical(sellerAddress, _sentinel)
          ? this.sellerAddress
          : sellerAddress as String?,
      sellerDistrictName: identical(sellerDistrictName, _sentinel)
          ? this.sellerDistrictName
          : sellerDistrictName as String?,
      sellerPhone: identical(sellerPhone, _sentinel)
          ? this.sellerPhone
          : sellerPhone as String?,
      sellerPartnerRole: identical(sellerPartnerRole, _sentinel)
          ? this.sellerPartnerRole
          : UserRole.fromValue(sellerPartnerRole as String?),
    );
  }
}

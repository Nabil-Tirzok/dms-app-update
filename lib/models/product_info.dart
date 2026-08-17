class ProductInfo {
  final int id;
  final String name;
  final String displayName;
  final double price;
  final double? retailerPrice;
  final double discount;
  final String imageUrl;
  final double? stock;
  final String? uom;
  final int orderAmount;

  ProductInfo({
    required this.id,
    required this.name,
    required this.displayName,
    required this.price,
    required this.retailerPrice,
    required this.discount,
    required this.imageUrl,
    required this.stock,
    this.orderAmount = 0,
    this.uom,
  });

  factory ProductInfo.fromJson(Map<String, dynamic> json) {
    final attributesJson = json['attributes'] as List<dynamic>?;
    Map<String, dynamic>? firstAttribute;
    String? uom;
    if (attributesJson != null && attributesJson.isNotEmpty) {
      firstAttribute = attributesJson.first as Map<String, dynamic>;
      uom = firstAttribute["value_name"];
    }
    return ProductInfo(
      id: json['id'],
      name: json['name'],
      displayName: json['display_name'],
      price: (json['lst_price'] as num).toDouble(),
      retailerPrice: null,
      discount: (json['dms_discount'] as num).toDouble(),
      imageUrl: json['image_url'] ?? '',
      stock: json['qty_available'] ?? 0.0,
      uom: uom,
    );
  }

  ProductInfo copyWith({
    int? id,
    String? name,
    String? displayName,
    double? price,
    double? retailerPrice,
    double? discount,
    String? imageUrl,
    double? stock,
    int? orderAmount,
  }) {
    return ProductInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      price: price ?? this.price,
      retailerPrice: retailerPrice ?? this.retailerPrice,
      discount: discount ?? this.discount,
      imageUrl: imageUrl ?? this.imageUrl,
      stock: stock ?? this.stock,
      orderAmount: orderAmount ?? this.orderAmount,
    );
  }

  ProductInfo resetRetailerPrice() {
    return ProductInfo(
      id: id,
      name: name,
      displayName: displayName,
      price: price,
      retailerPrice: null,
      discount: discount,
      imageUrl: imageUrl,
      stock: stock,
      orderAmount: orderAmount,
      uom: uom,
    );
  }
}

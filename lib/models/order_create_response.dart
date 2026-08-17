class OrderCreateResponse {
  String? orderId;
  double? totalAmount;

  OrderCreateResponse({this.orderId, this.totalAmount});

  factory OrderCreateResponse.fromJson(Map<String, dynamic> json) {
    return OrderCreateResponse(
      orderId: json['name'] as String?,
      totalAmount: (json['amount_total'] as num?)?.toDouble(),
    );
  }
}

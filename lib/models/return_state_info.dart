import 'package:dms_app/models/picking.dart';

class ReturnLine {
  final int? moveId;
  final double? quantity;

  ReturnLine({this.moveId, this.quantity});

  Map<String, dynamic> toJson() {
    return {'move_id': moveId, 'quantity': quantity};
  }
}

class ReturnCreateInfo {
  final Picking? picking;
  final String? reason;
  final List<ReturnLine>? returnLines;

  ReturnCreateInfo copyWith({
    Picking? picking,
    String? reason,
    List<ReturnLine>? returnLines,
  }) {
    return ReturnCreateInfo(
      picking: picking,
      reason: reason,
      returnLines: returnLines,
    );
  }

  ReturnCreateInfo({this.picking, this.reason, this.returnLines});

  Map<String, dynamic> toJson() {
    return {
      'picking_id': picking != null && picking!.id != null ? picking!.id : null,
      'refund': 'no',
      'reason': reason,
      'lines': returnLines?.map((line) => line.toJson()).toList(),
    };
  }
}

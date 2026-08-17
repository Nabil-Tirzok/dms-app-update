import 'package:dms_app/models/invoice_info.dart';
import 'package:dms_app/models/partner.dart';

class PaymentInfo {
  final int? journalId;
  final double? paidAmount;
  final String? imageName;
  final String? image;
  final int? invoiceId;

  const PaymentInfo({
    this.journalId,
    this.paidAmount,
    this.imageName,
    this.image,
    this.invoiceId,
  });

  PaymentInfo copyWith({
    int? journalId,
    double? amount,
    double? paidAmount,
    String? imageName,
    String? image,
    int? invoiceId,
  }) {
    return PaymentInfo(
      journalId: journalId ?? this.journalId,
      paidAmount: paidAmount ?? this.paidAmount,
      imageName: imageName ?? this.imageName,
      image: image ?? this.image,
      invoiceId: invoiceId ?? this.invoiceId,
    );
  }

  Map<String, dynamic> paymentRegisterApi() {
    return {
      "invoice_id": invoiceId,
      "amount": paidAmount,
      "image_name": imageName,
      "image": image,
      "journal_id": journalId,
    };
  }

  Map<String, dynamic> toRegisterPaymentApiJson({
    List<PaymentInfo>? paymentInfos,
    String? memo,
  }) {
    return {
      "payments":
          paymentInfos
              ?.where((p) => (p.paidAmount ?? 0) > 0)
              .map((p) => p.paymentRegisterApi())
              .toList() ??
          [],
      "memo": memo,
    };
  }
}

class RegisterPaymentState {
  final PartnerDetailedInfo? partner;
  final Map<int, PaymentInfo>? paymentMap;
  final List<Invoice>? invoices;
  final PaymentMethod? paymentMethod;
  final DateTime? paymentDate;
  final String? checkNo;
  final String? memo;
  final double? totalDueAmount;

  const RegisterPaymentState({
    this.partner,
    this.paymentMap,
    this.paymentMethod,
    this.invoices,
    this.paymentDate,
    this.checkNo,
    this.memo,
    this.totalDueAmount = 0,
  });

  RegisterPaymentState copyWith({
    PartnerDetailedInfo? partner,
    final Map<int, PaymentInfo>? paymentMap,
    List<Invoice>? invoices,
    PaymentMethod? paymentMethod,
    DateTime? paymentDate,
    String? checkNo,
    String? memo,
    double? totalDueAmount,
  }) {
    return RegisterPaymentState(
      partner: partner ?? this.partner,
      paymentMap: paymentMap ?? this.paymentMap,
      invoices: invoices ?? this.invoices,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentDate: paymentDate ?? this.paymentDate,
      checkNo: checkNo ?? this.checkNo,
      memo: memo ?? this.memo,
      totalDueAmount: totalDueAmount ?? this.totalDueAmount,
    );
  }
}

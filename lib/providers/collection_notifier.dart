import 'package:dms_app/models/register_payment.dart';
import 'package:dms_app/models/invoice_info.dart';
import 'package:dms_app/models/partner.dart';
import 'package:flutter_riverpod/legacy.dart';

class RegisterPaymentNotifier extends StateNotifier<RegisterPaymentState> {
  RegisterPaymentNotifier() : super(const RegisterPaymentState());

  // Partner
  void setPartner(PartnerDetailedInfo partner) {
    state = state.copyWith(partner: partner);
  }

  void clearPartner() {
    state = state.copyWith(partner: null);
  }

  // Invoices
  void setInvoices(List<Invoice> invoices) {
    state = state.copyWith(invoices: invoices);
  }

  void addPaymentInfos(final Map<int, PaymentInfo>? paymentMap) {
    state = state.copyWith(paymentMap: paymentMap);
  }

  void clearInvoices() {
    state = state.copyWith(invoices: []);
  }

  void addTotalDue(double? amount) {
    state = state.copyWith(totalDueAmount: amount);
  }

  void clearTotalDue() {
    state = state.copyWith(totalDueAmount: null);
  }

  // Payment method
  void setPaymentMethod(PaymentMethod method) {
    state = state.copyWith(paymentMethod: method);
  }

  // Date
  void setPaymentDate(DateTime date) {
    state = state.copyWith(paymentDate: date);
  }

  // Check number
  void setCheckNo(String? checkNo) {
    state = state.copyWith(checkNo: checkNo);
  }

  // Memo
  void setMemo(String? memo) {
    state = state.copyWith(memo: memo);
  }

  // Reset
  void reset() {
    state = const RegisterPaymentState();
  }
}

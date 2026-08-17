import 'package:dms_app/models/invoice_line.dart';
import 'package:dms_app/models/partner_info.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/material.dart';

enum PaymentMethod {
  bank("bank", "Bank", Icons.account_balance, Color(0xFF1976D2)),
  cash("cash", "Cash", Icons.attach_money, Color(0xFF00C853)),
  cheque("cheque", "Cheque", Icons.receipt_long, Color(0xFFE8EAF6)),
  bkash("bkash", "Bkash", Icons.payments, Color(0xFFC2185B)),
  nagad("nagad", "Nagad", Icons.account_balance_wallet, Color(0xFFF4511E)),
  unknown("unknown", "Unknown", Icons.question_mark, Colors.grey);

  final String? value;
  final String displayValue;
  final IconData iconData;
  final Color color;

  const PaymentMethod(this.value, this.displayValue, this.iconData, this.color);
  static PaymentMethod fromValue(String? value) {
    if (value == null || value.isEmpty) return PaymentMethod.unknown;
    final normalized = value.toLowerCase();

    return PaymentMethod.values.firstWhere(
      (e) => e.value == normalized,
      orElse: () => PaymentMethod.unknown,
    );
  }
}

enum InvoiceState {
  posted("posted", "Posted", Icons.check_circle_outline, Color(0xFF42A5F5)),
  draft("draft", "Draft", Icons.edit_document, Color(0xFFFFC107)),
  cancel("cancel", "Cancelled", Icons.cancel, Color(0xFFD32F2F)),
  unknown("unknown", "Unknown", Icons.help_outline, Color(0xFF9E9E9E));

  final String? value;
  final String displayValue;
  final IconData iconData;
  final Color color;

  const InvoiceState(this.value, this.displayValue, this.iconData, this.color);
  static InvoiceState fromValue(String? value) {
    if (value == null || value.isEmpty) return InvoiceState.unknown;
    final normalized = value.toLowerCase();

    return InvoiceState.values.firstWhere(
      (e) => e.value == normalized,
      orElse: () => InvoiceState.unknown,
    );
  }
}

enum PaymentState {
  notPaid("not_paid", "Unpaid", Icons.access_time_filled, Color(0xFFD6A654)),
  paid("paid", "", Icons.check_circle, Color(0xFF00C853)),
  partial("partial", "Partial", Icons.timelapse, Color(0xFFE57373)),
  unknown("unknown", "Unknown", Icons.receipt_long, Color(0xFF90A4AE));

  final String? value;
  final String displayValue;
  final IconData iconData;
  final Color color;

  const PaymentState(this.value, this.displayValue, this.iconData, this.color);
  static PaymentState fromValue(String? value) {
    if (value == null || value.isEmpty) return PaymentState.unknown;
    final normalized = value.toLowerCase();

    return PaymentState.values.firstWhere(
      (e) => e.value == normalized,
      orElse: () => PaymentState.unknown,
    );
  }
}

class InvoiceSummary {
  final double? totalPaidAmount;
  final double? totalRemainingDue;

  InvoiceSummary({
    required this.totalPaidAmount,
    required this.totalRemainingDue,
  });

  factory InvoiceSummary.fromJson(Map<String, dynamic> json) {
    return InvoiceSummary(
      totalPaidAmount: JsonParse.asDouble(
        json['total_paid_amount'],
        'total_paid_amount',
        json,
      ),
      totalRemainingDue: JsonParse.asDouble(
        json['total_remaining_due'],
        'total_remaining_due',
        json,
      ),
    );
  }
}

class Invoice {
  final int? id;
  final String? reference;
  final DateTime? invoiceDate;
  final DateTime? dueDate;
  final String? sourceDocument;
  final String? paymentType;
  final InvoiceState? invoiceState;
  final PaymentState paymentState;
  final String? stateDisplay;
  final double? amountTotal;
  final double? amountTax;
  final double? amountUntaxed;
  final double? amountResidual;
  final double? amountPaid;
  final String? currency;
  final Partner? partner;
  final PaymentMethod paymentMethod;
  final List<InvoiceLine> invoiceLines;

  Invoice({
    required this.id,
    required this.reference,
    this.invoiceDate,
    this.dueDate,
    required this.sourceDocument,
    required this.paymentType,
    required this.invoiceState,
    this.paymentState = PaymentState.unknown,
    required this.stateDisplay,
    required this.amountTotal,
    required this.amountTax,
    required this.amountUntaxed,
    required this.amountResidual,
    required this.amountPaid,
    required this.currency,
    this.partner,
    required this.invoiceLines,
    this.paymentMethod = PaymentMethod.unknown,
  });

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: JsonParse.asInt(json['id'], 'id', json),
      reference: JsonParse.asString(json['reference'], 'reference', json),
      invoiceDate: JsonParse.asDateTime(
        json['invoice_date'],
        'invoice_date',
        json,
      ),
      dueDate: JsonParse.asDateTime(json['due_date'], 'due_date', json),
      sourceDocument: JsonParse.asString(
        json['source_document'],
        'source_document',
        json,
      ),
      paymentType: JsonParse.asString(
        json['payment_type'],
        'payment_type',
        json,
      ),
      invoiceState: InvoiceState.fromValue(json['state']),
      paymentState: PaymentState.fromValue(json['payment_state']),
      stateDisplay: JsonParse.asString(
        json['state_display'],
        'state_display',
        json,
      ),
      amountTotal: JsonParse.asDouble(
        json['amount_total'],
        'amount_total',
        json,
      ),
      amountTax: JsonParse.asDouble(json['amount_tax'], 'amount_tax', json),
      amountUntaxed: JsonParse.asDouble(
        json['amount_untaxed'],
        'amount_untaxed',
        json,
      ),
      amountResidual: JsonParse.asDouble(
        json['amount_residual'],
        'amount_residual',
        json,
      ),
      amountPaid: JsonParse.asDouble(json['amount_paid'], 'amount_paid', json),
      currency: JsonParse.asString(json['currency'], 'currency', json),
      partner: json['partner'] == null
          ? null
          : Partner.fromJson(json['partner']),
      invoiceLines: (json['invoice_lines'] as List? ?? [])
          .map((e) => InvoiceLine.fromJson(e))
          .toList(),
      paymentMethod: PaymentMethod.fromValue(json['payment_method']),
    );
  }
}

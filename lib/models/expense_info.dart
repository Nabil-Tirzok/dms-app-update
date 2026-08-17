import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/painting.dart';

enum ExpenseState {
  all(null, "All", Color(0xFFFFFFFF), Color(0xFFFFFFFF)),
  draft("draft", "Draft", Color(0xFF4B5563), Color(0xFFF3F4F6)),
  reported("reported", "Reported", Color(0xFFB45309), Color(0xFFFEF3C7)),
  approved("approved", "Approved", Color(0xFF15803D), Color(0xFFDCFCE7)),
  done("done", "Done", Color(0xFF1E3A8A), Color(0xFFDBEAFE)),
  refused("refused", "Refused", Color(0xFFB91C1C), Color(0xFFFEE2E2)),
  unknown("unknown", "Unknown", Color(0xFF4B5563), Color(0xFFF1F5F9));

  final String? value;
  final String displayValue;
  final Color color;
  final Color bgColor;

  const ExpenseState(this.value, this.displayValue, this.color, this.bgColor);

  static ExpenseState fromValue(String? value) {
    if (value == null || value.isEmpty) return ExpenseState.unknown;
    final normalized = value.toLowerCase();

    return ExpenseState.values.firstWhere(
      (e) => e.value == normalized,
      orElse: () => ExpenseState.unknown,
    );
  }
}

class ExpenseItem {
  final int? id;
  final DateTime? date;
  final String? name;
  final String? description;
  final int? expenseTypeId;
  final String? expenseType;
  final String? expenseTypeImageUrl;
  final String? expenseCategory;
  final double? amount;
  final String? currency;
  final ExpenseState? state;
  final String? reference;
  final int? sheetId;
  final String? sheetName;
  final String? approvedBy;
  final DateTime? approvedOn;
  final String? refusedReason;
  final int? attachmentCount;
  final List<String?>? attachments;

  const ExpenseItem({
    this.id,
    this.date,
    this.name,
    this.description,
    this.expenseTypeId,
    this.expenseType,
    this.expenseTypeImageUrl,
    this.expenseCategory,
    this.amount,
    this.currency,
    this.state,
    this.reference,
    this.sheetId,
    this.sheetName,
    this.approvedBy,
    this.approvedOn,
    this.refusedReason,
    this.attachmentCount,
    this.attachments,
  });

  factory ExpenseItem.fromJson(Map<String, dynamic> json) {
    return ExpenseItem(
      id: JsonParse.asInt(json['id'], 'id', json),
      date: JsonParse.asDateTime(json['date'], 'date', json),
      name: JsonParse.asString(json['name'], 'name', json),
      description: JsonParse.asString(json['description'], 'description', json),
      expenseTypeId: JsonParse.asInt(
        json['expense_type_id'],
        'expense_type_id',
        json,
      ),
      expenseType: JsonParse.asString(
        json['expense_type'],
        'expense_type',
        json,
      ),
      expenseTypeImageUrl: JsonParse.asString(
        json['expense_type_image_url'],
        'expense_type_image_url',
        json,
      ),
      expenseCategory: JsonParse.asString(
        json['expense_category'],
        'expense_category',
        json,
      ),
      amount: JsonParse.asDouble(json['amount'], 'amount', json),
      currency: JsonParse.asString(json['currency'], 'currency', json),
      state: ExpenseState.fromValue(
        JsonParse.asString(json['state'], 'state', json),
      ),
      reference: JsonParse.asString(json['reference'], 'reference', json),
      sheetId: JsonParse.asInt(json['sheet_id'], 'sheet_id', json),
      sheetName: JsonParse.asString(json['sheet_name'], 'sheet_name', json),
      approvedBy: JsonParse.asString(json['approved_by'], 'approved_by', json),
      approvedOn: JsonParse.asDateTime(
        json['approved_on'],
        'approved_on',
        json,
      ),
      refusedReason: JsonParse.asString(
        json['refused_reason'],
        'refused_reason',
        json,
      ),
      attachmentCount: JsonParse.asInt(
        json['attachment_count'],
        'attachment_count',
        json,
      ),
      attachments: (json['attachments'] as List?)
          ?.map((e) => e['file_url'] as String?)
          .toList(),
    );
  }

  static List<ExpenseItem> fromList(dynamic json) {
    if (json == null || json is! List) return [];

    List<ExpenseItem> expenses = json
        .map((item) => ExpenseItem.fromJson(item as Map<String, dynamic>))
        .toList();

    return expenses;
  }
}

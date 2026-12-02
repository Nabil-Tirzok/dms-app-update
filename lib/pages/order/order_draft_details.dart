import 'package:dms_app/database/local_order_database.dart';
import 'package:flutter/material.dart';

class OrderDraftDetails extends StatelessWidget {
  final OfflineOrderDraft draft;

  const OrderDraftDetails({super.key, required this.draft});

  static const Color _primary = Color(0xFF50349B);
  static const Color _blue = Color(0xFF2866B1);
  static const Color _background = Color(0xFFF7FAFF);
  static const Color _textDark = Color(0xFF101F42);
  static const Color _textLight = Color(0xFF607BAE);
  static const Color _border = Color(0xFFE2ECFC);

  @override
  Widget build(BuildContext context) {
    final payload = draft.payload;
    final products = _products;

    final subtotal = _number(payload['totalOrderAmount']);
    final discount = _number(payload['totalDiscount']);
    final grandTotal = subtotal - discount;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _textDark,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Order Details',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: _textDark,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(15, 12, 15, 30),
        children: [
          _buildHeroSection(),

          const SizedBox(height: 25),

          _buildSyncStatusBanner(),

          const SizedBox(height: 15),

          _buildOfflineInformation(),

          const SizedBox(height: 15),

          _buildSection(
            title: 'Order Information',
            icon: Icons.receipt_long_rounded,
            children: [
              _buildInfoRow(
                Icons.category_rounded,
                'Order Type',
                _saleTypeLabel,
              ),
              _buildInfoRow(Icons.description_rounded, 'Draft ID', draft.id),
              _buildInfoRow(
                Icons.access_time_rounded,
                'Saved Time',
                _formatDate(draft.createdAt),
              ),
              if (draft.attemptCount > 0)
                _buildInfoRow(
                  Icons.sync_rounded,
                  'Sync Attempts',
                  draft.attemptCount.toString(),
                ),
              if (draft.serverOrderId?.isNotEmpty == true)
                _buildInfoRow(
                  Icons.cloud_done_rounded,
                  'Server Order ID',
                  draft.serverOrderId!,
                ),
              if (draft.syncedAt != null)
                _buildInfoRow(
                  Icons.check_circle_outline_rounded,
                  'Synced Time',
                  _formatDate(draft.syncedAt!),
                ),
              if (_text(payload['paymentType']).isNotEmpty)
                _buildInfoRow(
                  Icons.payment_rounded,
                  'Payment Type',
                  _text(payload['paymentType']),
                ),
              if (_text(payload['deliveryDate']).isNotEmpty)
                _buildInfoRow(
                  Icons.calendar_month_rounded,
                  'Delivery Date',
                  _formatDateString(payload['deliveryDate']),
                ),
            ],
          ),

          const SizedBox(height: 15),

          _buildSection(
            title: draft.saleType == 'secondary'
                ? 'Retailer Details'
                : 'Partner Details',
            icon: Icons.store_rounded,
            children: [
              _buildInfoRow(
                Icons.person_rounded,
                'Name',
                _firstText(payload, ['shopName', 'partner'], draft.partnerName),
              ),
              _buildOptionalInfoRow(
                Icons.location_on_rounded,
                'Address',
                payload['address'],
              ),
              _buildOptionalInfoRow(
                Icons.map_rounded,
                'Area',
                payload['areaName'],
              ),
              _buildOptionalInfoRow(
                Icons.location_city_rounded,
                'District',
                payload['districtName'],
              ),
              _buildOptionalInfoRow(
                Icons.phone_rounded,
                'Phone',
                payload['phone'],
              ),
            ],
          ),

          if (draft.saleType == 'secondary') ...[
            const SizedBox(height: 15),

            _buildSection(
              title: 'Dealer Details',
              icon: Icons.business_rounded,
              children: [
                _buildInfoRow(
                  Icons.person_rounded,
                  'Name',
                  _firstText(payload, [
                    'sellerShopName',
                    'sellerPartner',
                  ], draft.sellerName ?? '-'),
                ),
                _buildOptionalInfoRow(
                  Icons.location_on_rounded,
                  'Address',
                  payload['sellerAddress'],
                ),
                _buildOptionalInfoRow(
                  Icons.map_rounded,
                  'Area',
                  payload['sellerAreaName'],
                ),
                _buildOptionalInfoRow(
                  Icons.location_city_rounded,
                  'District',
                  payload['sellerDistrictName'],
                ),
                _buildOptionalInfoRow(
                  Icons.phone_rounded,
                  'Phone',
                  payload['sellerPhone'],
                ),
              ],
            ),
          ],

          const SizedBox(height: 15),

          _buildSection(
            title: 'Products (${products.length})',
            icon: Icons.inventory_2_rounded,
            children: products.isEmpty
                ? [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 15),
                      child: Center(
                        child: Text(
                          'No product details saved',
                          style: TextStyle(color: _textLight, fontSize: 14),
                        ),
                      ),
                    ),
                  ]
                : [
                    for (int index = 0; index < products.length; index++) ...[
                      _buildProductRow(products[index], index + 1),
                      if (index != products.length - 1)
                        const Divider(height: 22, color: _border),
                    ],
                  ],
          ),

          const SizedBox(height: 15),

          _buildSection(
            title: 'Order Summary',
            icon: Icons.account_balance_wallet_rounded,
            children: [
              _buildSummaryRow('Subtotal', _currency(subtotal)),
              _buildSummaryRow(
                'Discount',
                '- ${_currency(discount)}',
                valueColor: Colors.redAccent,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(color: _border),
              ),
              _buildSummaryRow(
                'Grand Total',
                _currency(grandTotal),
                emphasized: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // HERO SECTION
  // ---------------------------------------------------------

  Widget _buildHeroSection() {
    return Column(
      children: [
        Container(
          height: 135,
          width: 135,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _heroBackground,
            border: Border.all(color: _heroBorder, width: 9),
          ),
          child: Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _heroInnerBackground,
            ),
            child: Icon(_heroIcon, size: 55, color: _heroColor),
          ),
        ),

        const SizedBox(height: 18),

        Text(
          _heroTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: _textDark,
            letterSpacing: -0.5,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          _heroDescription,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, height: 1.55, color: _textLight),
        ),
      ],
    );
  }

  String get _heroTitle {
    switch (draft.status) {
      case 'pending_sync':
        return 'Order Saved Offline';

      case 'syncing':
        return 'Order Sync In Progress';

      case 'synced':
        return 'Order Synced Successfully';

      case 'failed':
        return 'Order Sync Failed';

      case 'needs_review':
        return 'Order Needs Review';

      default:
        return 'Order Details';
    }
  }

  String get _heroDescription {
    switch (draft.status) {
      case 'pending_sync':
        return 'Your order is saved on this device and is waiting '
            'to be synced with the server.';

      case 'syncing':
        return 'Your order is currently being submitted to the server.';

      case 'synced':
        return 'Your order has been successfully submitted '
            'to the server.';

      case 'failed':
        return 'Your order could not be synced. '
            'Check the failure reason below.';

      case 'needs_review':
        return 'The sync result is uncertain. Verify the order '
            'on the server before attempting another submission.';

      default:
        return 'View the saved order information and sync status.';
    }
  }

  IconData get _heroIcon {
    switch (draft.status) {
      case 'pending_sync':
        return Icons.cloud_upload_rounded;

      case 'syncing':
        return Icons.sync_rounded;

      case 'synced':
        return Icons.cloud_done_rounded;

      case 'failed':
        return Icons.cloud_off_rounded;

      case 'needs_review':
        return Icons.visibility_rounded;

      default:
        return Icons.receipt_long_rounded;
    }
  }

  Color get _heroColor => _statusColor;

  Color get _heroBackground => _statusColor.withAlpha(15);

  Color get _heroBorder => _statusColor.withAlpha(30);

  Color get _heroInnerBackground => _statusColor.withAlpha(25);

  // ---------------------------------------------------------
  // SECTION CARD
  // ---------------------------------------------------------

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 16, 15, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5477AA).withAlpha(12),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: _blue, size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ...children,
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // INFORMATION ROW
  // ---------------------------------------------------------

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFEEF5FF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: _blue, size: 19),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: _textLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          Flexible(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Text(
                value,
                textAlign: TextAlign.end,
                softWrap: true,
                style: const TextStyle(
                  fontSize: 13,
                  color: _textDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionalInfoRow(IconData icon, String label, Object? value) {
    final text = _text(value);

    if (text.isEmpty) {
      return const SizedBox.shrink();
    }

    return _buildInfoRow(icon, label, text);
  }

  // ---------------------------------------------------------
  // PRODUCT ROW
  // ---------------------------------------------------------

  Widget _buildProductRow(Map<String, dynamic> product, int index) {
    final quantity = _number(product['orderAmount']);

    final price = _number(product['retailerPrice'] ?? product['price']);

    final name = _firstText(product, ['displayName', 'name'], 'Product');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              '$index',
              style: const TextStyle(
                fontSize: 15,
                color: _blue,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                softWrap: true,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _textDark,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                '${_formatQuantity(quantity)} × ${_currency(price)}',
                style: const TextStyle(fontSize: 12, color: _textLight),
              ),
            ],
          ),
        ),

        const SizedBox(width: 6),

        Text(
          _currency(quantity * price),
          textAlign: TextAlign.end,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: _primary,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------
  // ORDER SUMMARY
  // ---------------------------------------------------------

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool emphasized = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: emphasized ? 16 : 14,
                fontWeight: emphasized ? FontWeight.w800 : FontWeight.w500,
                color: emphasized ? _textDark : _textLight,
              ),
            ),
          ),

          Text(
            value,
            style: TextStyle(
              fontSize: emphasized ? 19 : 14,
              fontWeight: FontWeight.w800,
              color: valueColor ?? (emphasized ? _primary : _textDark),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // SYNC STATUS BANNER
  // ---------------------------------------------------------

  Widget _buildSyncStatusBanner() {
    final statusColor = _statusColor;
    final error = _text(draft.lastError);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: statusColor.withAlpha(15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withAlpha(55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: statusColor.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(_statusIcon, color: statusColor, size: 23),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),

                Text(
                  _statusLabel,
                  style: TextStyle(
                    fontSize: 16,
                    color: statusColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                if (draft.serverOrderId?.isNotEmpty == true) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Server order ID: ${draft.serverOrderId}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: _textDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],

                if (draft.syncedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Synced: ${_formatDate(draft.syncedAt!)}',
                    style: const TextStyle(fontSize: 12, color: _textLight),
                  ),
                ],

                if (draft.status == 'needs_review') ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Check whether this order reached the server '
                    'before retrying.',
                    style: TextStyle(
                      fontSize: 12,
                      color: _textLight,
                      height: 1.4,
                    ),
                  ),
                ],

                if (draft.status == 'failed') ...[
                  const SizedBox(height: 10),
                  Text(
                    error.isNotEmpty
                        ? error
                        : 'No failure reason was recorded. '
                              'Check the application logs for details.',
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Colors.red,
                    ),
                  ),
                ] else if (error.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    error,
                    softWrap: true,
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // STATUS-AWARE INFORMATION
  // ---------------------------------------------------------

  Widget _buildOfflineInformation() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _informationBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: _informationIconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _informationIcon,
              color: _informationIconColor,
              size: 23,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              _informationText,
              style: TextStyle(
                fontSize: 13,
                height: 1.55,
                color: _informationTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _informationText {
    switch (draft.status) {
      case 'pending_sync':
        return 'This order is securely stored on your device '
            'and is waiting to sync with the server. ';

      case 'synced':
        return 'This order has been successfully synchronized '
            'with the server. Your order data has been submitted.';

      case 'failed':
        return 'This order could not be synchronized. '
            'Review the failure reason above before attempting '
            'to submit the order again.';

      default:
        return 'This screen displays the saved order information '
            'and its current synchronization status.';
    }
  }

  Color get _informationBackground {
    switch (draft.status) {
      case 'failed':
        return const Color(0xFFFFEEEE);

      case 'needs_review':
        return const Color(0xFFF0EBFF);

      case 'synced':
        return const Color(0xFFE7F7ED);

      default:
        return const Color(0xFFE6F0FF);
    }
  }

  Color get _informationIconBackground {
    switch (draft.status) {
      case 'failed':
        return const Color(0xFFFFD5D5);

      case 'needs_review':
        return const Color(0xFFDED4FF);

      case 'synced':
        return const Color(0xFFC8EED5);

      default:
        return const Color(0xFFC8DEFF);
    }
  }

  Color get _informationIconColor {
    switch (draft.status) {
      case 'failed':
        return Colors.red;

      case 'needs_review':
        return const Color(0xFF6040B5);

      case 'synced':
        return const Color(0xFF168348);

      default:
        return const Color(0xFF1765B8);
    }
  }

  Color get _informationTextColor {
    switch (draft.status) {
      case 'failed':
        return const Color(0xFF9B3030);

      case 'needs_review':
        return const Color(0xFF6040B5);

      case 'synced':
        return const Color(0xFF287A49);

      default:
        return const Color(0xFF4C6FA8);
    }
  }

  IconData get _informationIcon {
    switch (draft.status) {
      case 'failed':
        return Icons.error_outline_rounded;

      case 'needs_review':
        return Icons.visibility_rounded;

      case 'synced':
        return Icons.check_circle_outline_rounded;

      default:
        return Icons.info_rounded;
    }
  }

  // ---------------------------------------------------------
  // STATUS HELPERS
  // ---------------------------------------------------------

  String get _statusLabel {
    switch (draft.status) {
      case 'pending_sync':
        return 'Pending Sync';

      case 'syncing':
        return 'Syncing';

      case 'synced':
        return 'Synced Successfully';

      case 'failed':
        return 'Failed';

      case 'needs_review':
        return 'Needs Review';

      default:
        return draft.status.replaceAll('_', ' ');
    }
  }

  Color get _statusColor {
    switch (draft.status) {
      case 'pending_sync':
        return const Color(0xFFFF8500);

      case 'syncing':
        return _primary;

      case 'needs_review':
        return const Color(0xFF6040B5);

      case 'synced':
        return const Color(0xFF16A45A);

      case 'failed':
        return const Color(0xFFE53935);

      default:
        return _textLight;
    }
  }

  IconData get _statusIcon {
    switch (draft.status) {
      case 'pending_sync':
        return Icons.cloud_upload_rounded;

      case 'syncing':
        return Icons.sync_rounded;

      case 'needs_review':
        return Icons.visibility_rounded;

      case 'synced':
        return Icons.cloud_done_rounded;

      case 'failed':
        return Icons.error_outline_rounded;

      default:
        return Icons.sync_rounded;
    }
  }

  // ---------------------------------------------------------
  // DATA HELPERS
  // ---------------------------------------------------------

  List<Map<String, dynamic>> get _products {
    final value = draft.payload['products'];

    if (value is! List) {
      return const [];
    }

    return value
        .whereType<Map>()
        .map((product) => Map<String, dynamic>.from(product))
        .toList();
  }

  String get _saleTypeLabel {
    return draft.saleType == 'secondary' ? 'Secondary Order' : 'Primary Order';
  }

  String _firstText(
    Map<String, dynamic> values,
    List<String> keys,
    String fallback,
  ) {
    for (final key in keys) {
      final value = _text(values[key]);

      if (value.isNotEmpty) {
        return value;
      }
    }

    return fallback;
  }

  String _text(Object? value) {
    return value?.toString().trim() ?? '';
  }

  double _number(Object? value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  String _currency(double value) {
    return '৳${value.toStringAsFixed(2)}';
  }

  String _formatQuantity(double value) {
    return value == value.roundToDouble() ? value.toInt().toString() : '$value';
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    final day = local.day.toString().padLeft(2, '0');
    final month = _monthName(local.month);
    final year = local.year;

    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';

    return '$day $month $year, $hour:$minute $period';
  }

  String _formatDateString(Object? value) {
    final date = DateTime.tryParse(_text(value));

    if (date == null) {
      return _text(value);
    }

    return _formatDate(date);
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }
}

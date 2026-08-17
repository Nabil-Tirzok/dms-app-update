import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/order_info.dart';
import 'package:dms_app/pages/order/select_partner.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:flutter/material.dart';

class OrderSuccess extends StatelessWidget {
  final UserRole role;
  final String partner;
  final double totalAmount;
  final int itemCount;
  final SaleType saleType;

  const OrderSuccess({
    super.key,
    required this.role,
    required this.partner,
    required this.totalAmount,
    required this.itemCount,
    required this.saleType,
  });

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    TextTheme textTheme = Theme.of(context).textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.onSecondary,
        leading: IconButton(
          icon: Icon(Icons.close, color: colorScheme.primary),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      ),
      backgroundColor: colorScheme.onSecondary,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: colorScheme.secondary,
                size: 100,
              ),
              const SizedBox(height: 15),
              Text(
                appText.saleRecordedSuccessfully,
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium!.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: colorScheme.secondaryFixedDim.withAlpha(
                      (0.3 * 255).round(),
                    ),
                    width: .8,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      _buildRow(
                        label: role.displayName,
                        value: partner,
                        colorScheme: colorScheme,
                      ),
                      Divider(
                        color: colorScheme.secondaryFixedDim.withAlpha(
                          (0.3 * 255).round(),
                        ),
                      ),
                      _buildRow(
                        label: appText.totalAmount,
                        value: '৳${totalAmount.toStringAsFixed(2)}',
                        colorScheme: colorScheme,
                      ),
                      Divider(
                        color: colorScheme.secondaryFixedDim.withAlpha(
                          (0.3 * 255).round(),
                        ),
                      ),
                      _buildRow(
                        label: appText.totalItems,
                        value: itemCount.toString(),
                        colorScheme: colorScheme,
                      ),
                    ],
                  ),
                ),
              ),
              // const SizedBox(height: 30),
              // AppButton(
              //   icon: Icons.file_download_outlined,
              //   label: "Download Invoice PDF",
              //   onPressed: () {},
              //   bgColor: colorScheme.primary,
              //   borderRadius: BorderRadius.circular(25),
              // ),
              // SizedBox(height: 10),
              // AppButton(
              //   icon: FontAwesomeIcons.whatsapp,
              //   label: "Share via WhatsApp",
              //   onPressed: () {},
              //   textColor: colorScheme.tertiaryFixed,
              //   bgColor: colorScheme.onSecondary,
              //   outlined: true,
              //   borderColor: colorScheme.tertiaryFixed,
              //   borderRadius: BorderRadius.circular(25),
              // ),
              SizedBox(height: 40),
              GestureDetector(
                onTap: () {
                  if (saleType == SaleType.primary) {
                    Navigator.of(context).pushAndRemoveUntil(
                      FadeRoute(page: PrimaryOrderPartnerList()),
                      (route) => route.isFirst,
                    );
                  }
                },
                child: Text(
                  appText.startNewSale,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.tertiaryFixed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow({
    required String label,
    required String value,
    required ColorScheme colorScheme,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.secondaryFixedDim,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

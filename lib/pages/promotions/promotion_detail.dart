import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/promotion.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';

class PromotionDetails extends StatelessWidget {
  final Promotion promotion;

  const PromotionDetails({super.key, required this.promotion});

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    return SafeArea(
      child: Scaffold(
        backgroundColor: themeData.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            appText.promotionListHeader,
            style: textTheme.headlineMedium!.copyWith(
              color: colorScheme.primary,
              fontSize: 18,
            ),
          ),
          leadingWidth: 56,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: colorScheme.primary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          backgroundColor: themeData.scaffoldBackgroundColor,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Text(
                  promotion.name ?? '',
                  style: textTheme.headlineLarge!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              SizedBox(height: 10),

              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    color: colorScheme.secondaryFixedDim,
                    size: 14,
                  ),
                  SizedBox(width: 4),
                  Text(
                    "Valid until ${IntlUtils.formatHumanReadableTimeFromString(promotion.endDate, Constants.mmMDdYyyySpaceDateFormat)}",
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 15),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colorScheme.primary, colorScheme.primaryContainer],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withAlpha(
                        (0.25 * 255).toInt(),
                      ),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          color: colorScheme.tertiaryFixedDim,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "PRIMARY BENEFIT",
                          style: textTheme.labelLarge!.copyWith(
                            color: colorScheme.tertiaryFixedDim,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      promotion.description ?? '',
                      style: textTheme.titleLarge!.copyWith(
                        color: colorScheme.onPrimary,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 10),

              AspectRatio(
                aspectRatio: 16 / 9,
                child: RoundedCachedImage(
                  imageUrl: promotion.imageUrl ?? "",
                  borderRadius: BorderRadius.circular(16),
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

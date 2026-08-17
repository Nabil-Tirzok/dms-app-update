import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/pages/connection/set_connection.dart';
import 'package:dms_app/pages/login/login_screen.dart';
import 'package:dms_app/providers/language_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LanguageSelectScreen extends ConsumerStatefulWidget {
  const LanguageSelectScreen({super.key});

  @override
  ConsumerState<LanguageSelectScreen> createState() => _LanguageSelectScreen();
}

class _LanguageSelectScreen extends ConsumerState<LanguageSelectScreen> {
  bool isBanglaSelected = false;
  bool isEnglishSelected = false;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final heightRatio = screenSize.height / Constants.baseScreenHeight;
    final widthRatio = screenSize.width / Constants.baseScreenWidth;
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: heightRatio * 80),
            Text(
              appText.chooseLanguage,
              style: textTheme.headlineLarge!.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: heightRatio * 20),
            Text(
              "আপনার পছন্দের ভাষা নির্বাচন করুন",
              style: textTheme.bodyMedium!.copyWith(
                color: colorScheme.onTertiary,
              ),
            ),
            SizedBox(height: 180),
            GestureDetector(
              onTap: () {
                setState(() {
                  isBanglaSelected = !isBanglaSelected;
                  isEnglishSelected = false;
                });
              },
              child: singleContainer(
                "বাংলা (Bangla)",
                Image.asset(Constants.bangladeshImage, height: 48),
                themeData,
                heightRatio * 80,
                widthRatio * 380,
                isBanglaSelected,
              ),
            ),
            SizedBox(height: 18),
            GestureDetector(
              onTap: () {
                setState(() {
                  isEnglishSelected = !isEnglishSelected;
                  isBanglaSelected = false;
                });
              },
              child: singleContainer(
                "English",
                SvgPicture.asset(Constants.wwwIconSvg, height: 25),
                themeData,
                heightRatio * 80,
                widthRatio * 380,
                isEnglishSelected,
              ),
            ),

            Spacer(),
            AppButton(
              label: "চালিয়ে যান",
              onPressed: () {
                if (!isBanglaSelected && !isEnglishSelected) {
                  CustomSnackBar.showError(
                    context,
                    'Please choose a language',
                    showCloseIcon: true,
                  );
                  return;
                }
                AppLanguageType appLanguageType = isBanglaSelected
                    ? AppLanguageType.bangla
                    : AppLanguageType.english;

                ref
                    .read(languageProvider.notifier)
                    .setLanguage(appLanguageType);
                final serverSettings = ref.read(serverProvider);

                if (serverSettings.status != ServerStatus.connected) {
                  Navigator.of(
                    context,
                  ).pushReplacement(FadeRoute(page: const ServerConnect()));
                  return;
                }
                Navigator.of(
                  context,
                ).pushReplacement(FadeRoute(page: LoginScreen()));
              },
              loading: isLoading,
              width: widthRatio * 380,
              height: heightRatio * 65,
              bgColor: colorScheme.primary,
              disabledBgColor: colorScheme.onTertiary,
              borderRadius: BorderRadius.all(Radius.circular(21)),
            ),
            SizedBox(height: 25),
            Text(
              "You can change language anytime from Settings",
              style: textTheme.bodySmall!.copyWith(
                color: colorScheme.onTertiaryFixedVariant,
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget singleContainer(
    String label,
    Widget icon,
    ThemeData themeData,
    double height,
    double width,
    bool isSelected,
  ) {
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final backgroundColor = isSelected
        ? colorScheme.surfaceContainerHighest
        : colorScheme.tertiary;

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(15),
        border: BoxBorder.all(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.onTertiaryFixedVariant,
          width: isSelected ? 2.5 : 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          SizedBox(width: 10),
          Text(
            label,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.primary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:dms_app/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class Reload extends StatelessWidget {
  final Function() onTap;

  const Reload({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(25),
        onTap: onTap,
        child: SvgPicture.asset(
          Constants.refreshIconSvg,
          colorFilter: ColorFilter.mode(
            colorScheme.tertiaryFixed,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

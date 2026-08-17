import 'package:dms_app/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ApiLoader extends StatelessWidget {
  final double? width;
  final double? height;

  const ApiLoader({super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        Constants.apiLoaderAnimation,
        width: width ?? 150,
        height: height ?? 150,
        fit: BoxFit.contain,
      ),
    );
  }
}

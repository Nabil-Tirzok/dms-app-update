import 'package:cached_network_image/cached_network_image.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RoundedCachedImage extends ConsumerWidget {
  final String imageUrl;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;
  final bool showAppIcon;

  const RoundedCachedImage({
    super.key,
    required this.imageUrl,
    this.width = 80,
    this.height = 80,
    this.borderRadius = const BorderRadius.all(Radius.circular(15)),
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
    this.showAppIcon = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authInfo = ref.watch(authProvider);

    if (imageUrl.isEmpty) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: Container(
          width: width,
          height: height,
          color: Colors.grey[300],
          child: errorWidget ?? Center(child: Icon(Icons.error)),
        ),
      );
    }
    final fullUrl = ref.read(serverProvider).baseUrl! + imageUrl;
    return ClipRRect(
      borderRadius: borderRadius,
      child: CachedNetworkImage(
        imageUrl: fullUrl,
        httpHeaders: {
          "Authorization": "Bearer ${authInfo.token}",
          // "X-TZK-DB": "tirzok_dms_v2",
        },
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) =>
            placeholder ?? Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) =>
            errorWidget ??
            Center(
              child: showAppIcon == false
                  ? Icon(Icons.error)
                  : Image.asset(Constants.companyImageIcon),
            ),
      ),
    );
  }
}

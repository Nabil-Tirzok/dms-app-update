import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AuthenticatedUserAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String token;
  final double size;

  const AuthenticatedUserAvatar({
    super.key,
    this.avatarUrl,
    required this.token,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      shape: const CircleBorder(),
      elevation: 4, // 👈 shadow strength (tweak 3–6)
      color: Colors.transparent,
      shadowColor: colorScheme.shadow,
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: (avatarUrl == null || avatarUrl!.isEmpty)
              ? _buildPlaceholder(colorScheme)
              : CachedNetworkImage(
                  imageUrl: avatarUrl!,
                  httpHeaders: {
                    "Authorization": "Bearer $token",
                    // "X-TZK-DB": "tirzok_dms_v2",
                  },
                  fit: BoxFit.cover,
                  placeholder: (context, url) => _buildLoader(colorScheme),
                  errorWidget: (context, url, error) =>
                      _buildPlaceholder(colorScheme),
                ),
        ),
      ),
    );
  }

  Widget _buildLoader(ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
      child: Center(
        child: SizedBox(
          width: size * 0.4,
          height: size * 0.4,
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surfaceContainerHighest,
      child: Icon(Icons.person, color: colorScheme.primary, size: size * 0.6),
    );
  }
}

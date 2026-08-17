import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/pages/login/login_screen.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/lowercase_text_formatter.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/qr_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ServerConnect extends ConsumerStatefulWidget {
  final bool isSettings;
  const ServerConnect({super.key, this.isSettings = false});

  @override
  ConsumerState<ServerConnect> createState() => _ServerConnectState();
}

class _ServerConnectState extends ConsumerState<ServerConnect>
    with TickerProviderStateMixin {
  final TextEditingController _urlController = TextEditingController();
  final FocusNode _urlFocusNode = FocusNode();
  bool _isConnected = false;
  String _appVersion = '0.0.0';
  bool _isLoading = false;

  // ── Animation 1: Gear rotation while loading ───────────────────────────────
  late final AnimationController _gearController;

  // ── Animation 2: Pulse scale on the gear container when connected ──────────
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  // ── Animation 3: Horizontal shake on the URL card for invalid input ────────
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  // ── Animation 4: Fade + slide-up entrance when the page first loads ────────
  late final AnimationController _entranceController;
  late final Animation<double> _entranceFade;
  late final Animation<Offset> _entranceSlide;

  // ── Animation 5: Status card slides up + fades in after each attempt ───────
  late final AnimationController _statusController;
  late final Animation<double> _statusFade;
  late final Animation<Offset> _statusSlide;

  @override
  void initState() {
    super.initState();
    _loadVersion();
    _urlFocusNode.addListener(() => setState(() {}));

    // 1. Gear – continuous rotation at 1 full turn per 1.5 s
    _gearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // 2. Pulse – 1 → 1.15 → 1 scale bounce, plays once on success
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _pulseAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 1),
        ]).animate(
          CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
        );

    // 3. Shake – left-right wiggle on invalid/empty URL
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _shakeAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
          TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 2),
          TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
          TweenSequenceItem(tween: Tween(begin: 10.0, end: 0.0), weight: 1),
        ]).animate(
          CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
        );

    // 4. Entrance – whole page fades up from a few pixels below on load
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _entranceFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOut),
    );
    _entranceSlide =
        Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(parent: _entranceController, curve: Curves.easeOut),
        );

    // 5. Status card – slides up from below and fades in after each attempt
    _statusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _statusFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _statusController, curve: Curves.easeOut),
    );
    _statusSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _statusController, curve: Curves.easeOut),
        );

    // Kick off entrance + status card on first paint
    _entranceController.forward();
    _statusController.forward();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _urlFocusNode.dispose();
    _gearController.dispose();
    _pulseController.dispose();
    _shakeController.dispose();
    _entranceController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  Future<void> _loadVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() => _appVersion = packageInfo.version);
  }

  /// Resets + plays the shake animation from the start.
  void _triggerShake() {
    _shakeController
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    final Color inActiveColor = const Color(0xFFCBD5E1);
    final Color activeColor = colorScheme.primary;
    final Color dimColor = const Color(0xFF94A3B8);

    // ── Status card content (unchanged logic) ────────────────────────────────
    Widget userMessage;
    BoxBorder userMessageBorder;
    Widget userIcon; // Widget (not Icon) so AnimatedSwitcher can key on it
    Color userMessageBackgroundColor;

    final ServerInfo serverInfo = ref.watch(serverProvider);

    if (serverInfo.testStatus == ServerStatus.notConfigured) {
      userMessage = Text(
        appText.connectionSecurityMessage,
        style: textTheme.bodySmall!.copyWith(
          color: colorScheme.onSecondaryContainer.withAlpha(
            (.45 * 255).round(),
          ),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      );
      userMessageBorder = Border.all(color: const Color(0xFFE3E2EC));
      userIcon = Icon(Icons.error_outlined, size: 16, color: dimColor);
      userMessageBackgroundColor = const Color(0xFFEEEFF5);
    } else if (serverInfo.testStatus == ServerStatus.connected) {
      userMessageBorder = Border.all(
        color: const Color(0xFF047857).withAlpha(50),
      );
      userMessage = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appText.connectedSuccessfully,
            style: textTheme.bodySmall!.copyWith(
              color: const Color(0xFF047857),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            serverInfo.testUrl!,
            style: textTheme.bodySmall!.copyWith(
              color: const Color(0xFF047857).withAlpha((.75 * 255).round()),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
      userIcon = const Icon(
        Icons.check_circle,
        size: 16,
        color: Color(0xFF047857),
      );
      userMessageBackgroundColor = const Color(0xFFE6F4F1);
    } else if (serverInfo.testStatus == ServerStatus.checking) {
      userMessageBorder = Border.all(color: const Color(0xFFD6B45A));
      userMessage = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appText.checkingConnection,
            style: textTheme.bodySmall!.copyWith(
              color: const Color(0xFFB8860B),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            serverInfo.testUrl!,
            style: textTheme.bodySmall!.copyWith(
              color: const Color(0xFF8B6914).withAlpha((.75 * 255).round()),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
      userIcon = const Icon(
        Icons.sync_rounded,
        size: 16,
        color: Color(0xFFB8860B),
      );
      userMessageBackgroundColor = const Color(0xFFFFF8E6);
    } else {
      userMessage = Text(
        appText.connectionFailure,
        style: textTheme.bodySmall!.copyWith(
          color: const Color(0xFF7F1D1D),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      );
      userMessageBorder = Border.all(
        color: const Color(0xFF7F1D1D).withAlpha((.3 * 255).round()),
      );
      userIcon = const Icon(
        Icons.error_sharp,
        size: 16,
        color: Color(0xFF7F1D1D),
      );
      userMessageBackgroundColor = const Color(
        0xFF7F1D1D,
      ).withAlpha((.1 * 255).round());
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      appBar: widget.isSettings
          ? AppBar(
              title: Text(
                appText.serverConfig,
                style: textTheme.headlineMedium!.copyWith(
                  color: colorScheme.primary,
                  fontSize: 18,
                ),
              ),
              backgroundColor: themeData.scaffoldBackgroundColor,
              elevation: 0,
              centerTitle: true,
              leadingWidth: 56,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: colorScheme.primary),
                onPressed: () => Navigator.pop(context),
              ),
            )
          : null,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 40,
                      horizontal: 20,
                    ),
                    child: Center(
                      // ── Animation 4: Entrance fade + slide ─────────────────
                      child: FadeTransition(
                        opacity: _entranceFade,
                        child: SlideTransition(
                          position: _entranceSlide,
                          child: Column(
                            children: [
                              // ── Gear icon: rotates (anim 1) + pulses (anim 2) ──
                              ScaleTransition(
                                scale: _pulseAnimation,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 25,
                                    horizontal: 20,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.secondaryFixedDim
                                        .withAlpha((.3 * 255).round()),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: RotationTransition(
                                    turns: _gearController,
                                    child: Icon(
                                      Icons.settings,
                                      size: 45,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              Text(
                                appText.connectToServer,
                                style: textTheme.headlineMedium!.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 10),

                              Text(
                                appText.setCompanyServer,
                                style: textTheme.bodySmall!.copyWith(
                                  color: colorScheme.onSecondaryContainer
                                      .withAlpha((.6 * 255).round()),
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: 20),

                              // ── URL card: shakes (anim 3) on invalid input ───────
                              AnimatedBuilder(
                                animation: _shakeAnimation,
                                builder: (context, child) =>
                                    Transform.translate(
                                      offset: Offset(_shakeAnimation.value, 0),
                                      child: child,
                                    ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 25,
                                    horizontal: 15,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.onPrimary,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: colorScheme.secondaryFixedDim
                                          .withAlpha((.2 * 255).round()),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (widget.isSettings)
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                            horizontal: 12,
                                          ),
                                          margin: const EdgeInsets.only(
                                            bottom: 14,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colorScheme.primary
                                                .withAlpha(8),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color: colorScheme.primary
                                                  .withAlpha(25),
                                              width: 1,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.link_rounded,
                                                    size: 13,
                                                    color: colorScheme.primary
                                                        .withAlpha(160),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    'Current Server',
                                                    style: textTheme.labelSmall
                                                        ?.copyWith(
                                                          color: colorScheme
                                                              .primary
                                                              .withAlpha(140),
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 10,
                                                        ),
                                                  ),
                                                  const Spacer(),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 7,
                                                          vertical: 3,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xFF047857,
                                                      ).withAlpha(20),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Container(
                                                          width: 5,
                                                          height: 5,
                                                          decoration:
                                                              const BoxDecoration(
                                                                color: Color(
                                                                  0xFF047857,
                                                                ),
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                        Text(
                                                          'Active',
                                                          style: textTheme
                                                              .labelSmall
                                                              ?.copyWith(
                                                                color:
                                                                    const Color(
                                                                      0xFF047857,
                                                                    ),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                fontSize: 9,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                serverInfo.baseUrl,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.labelSmall
                                                    ?.copyWith(
                                                      color:
                                                          colorScheme.primary,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 8,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),

                                      Text(
                                        appText.serverUrl,
                                        style: textTheme.bodyMedium!.copyWith(
                                          color:
                                              colorScheme.onSecondaryContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),

                                      const SizedBox(height: 5),

                                      AppTextField(
                                        controller: _urlController,
                                        focusNode: _urlFocusNode,
                                        hint: appText.yourCompanyUrlHint,
                                        hintColor: colorScheme.secondaryFixedDim
                                            .withAlpha((.3 * 255).round()),
                                        borderWidth: 1.2,
                                        fillColor:
                                            themeData.scaffoldBackgroundColor,
                                        textColor: colorScheme.primary,
                                        textFontSize: 12,
                                        enabledBorderColor: colorScheme
                                            .secondaryFixedDim
                                            .withAlpha((.2 * 255).round()),
                                        inputFormatters: [
                                          LowerCaseTextFormatter(),
                                        ],
                                        prefixIcon: Icon(
                                          Icons.dns_rounded,
                                          color: dimColor,
                                          size: 20,
                                        ),
                                      ),

                                      const SizedBox(height: 2),

                                      Row(
                                        children: [
                                          Text(
                                            '${appText.example}: ${appText.companyUrlExample}',
                                            style: textTheme.bodySmall!
                                                .copyWith(
                                                  color: colorScheme
                                                      .secondaryFixedDim,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 9,
                                                ),
                                          ),

                                          const Spacer(),

                                          InkWell(
                                            onTap: () async {
                                              final result =
                                                  await Navigator.push<String>(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          const QRScannerScreen(),
                                                    ),
                                                  );

                                              if (result == null) {
                                                return;
                                              }

                                              if (!context.mounted) return;

                                              _urlController.text = result;
                                            },
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.qr_code_scanner_sharp,
                                                  size: 16,
                                                  color: colorScheme.primary,
                                                ),

                                                Text(
                                                  appText.scanQrCode,
                                                  style: textTheme.bodySmall!
                                                      .copyWith(
                                                        color:
                                                            colorScheme.primary,
                                                        fontSize: 10,
                                                        letterSpacing: -0.3,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 25),

                              AppButton(
                                label: appText.testConnection,
                                bgColor: activeColor,
                                textColor: colorScheme.onPrimary,
                                loading: _isLoading,
                                onPressed: () async {
                                  FocusScope.of(context).unfocus();
                                  final String url = _urlController.text.trim();

                                  if (url.isEmpty) {
                                    _triggerShake();
                                    return;
                                  }

                                  final uri = Uri.tryParse(url);
                                  final isValidUrl =
                                      uri != null &&
                                      uri.hasScheme &&
                                      (uri.scheme == 'http' ||
                                          uri.scheme == 'https') &&
                                      uri.host.isNotEmpty;

                                  if (!isValidUrl) {
                                    _triggerShake();
                                    CustomSnackBar.showError(
                                      context,
                                      "Please enter a valid URL",
                                    );
                                    return;
                                  }

                                  // Start gear spinning
                                  _gearController
                                    ..reset()
                                    ..repeat();

                                  setState(() => _isLoading = true);

                                  try {
                                    final bool isConnected = await ref
                                        .read(serverProvider.notifier)
                                        .testConnection(baseUrl: url);

                                    // Stop gear naturally in place
                                    _gearController.stop();

                                    if (isConnected) {
                                      // Success pulse on the gear container
                                      _pulseController
                                        ..reset()
                                        ..forward();
                                    }

                                    // Re-animate the status card
                                    _statusController
                                      ..reset()
                                      ..forward();

                                    setState(() => _isConnected = isConnected);
                                  } finally {
                                    // Ensure gear always stops even on error
                                    if (_gearController.isAnimating) {
                                      _gearController.stop();
                                    }
                                    setState(() => _isLoading = false);
                                  }
                                },
                                borderRadius: BorderRadius.circular(15),
                              ),

                              const SizedBox(height: 10),

                              AppButton(
                                label: appText.saveAndContinue,
                                bgColor: _isConnected
                                    ? activeColor
                                    : inActiveColor,
                                textColor: _isConnected
                                    ? colorScheme.onPrimary
                                    : dimColor,
                                onPressed: () async {
                                  if (!_isConnected) {
                                    _triggerShake();
                                    return;
                                  }
                                  final authNotifier = ref.read(
                                    authProvider.notifier,
                                  );
                                  final serverNotifier = ref.read(
                                    serverProvider.notifier,
                                  );
                                  if (widget.isSettings) {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: Text(
                                          appText.serverChange,
                                          style: textTheme.headlineMedium!
                                              .copyWith(
                                                color: colorScheme.primary
                                                    .withAlpha(
                                                      (.75 * 255).round(),
                                                    ),
                                              ),
                                        ),
                                        content: Text(
                                          appText.logoutConfirmation,
                                          style: textTheme.bodyMedium!.copyWith(
                                            color: colorScheme
                                                .onSecondaryContainer
                                                .withAlpha((.8 * 255).round()),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        actions: [
                                          FilledButton(
                                            style: FilledButton.styleFrom(
                                              backgroundColor: Color(
                                                0xFF7F1D1D,
                                              ).withAlpha((.8 * 255).round()),
                                              foregroundColor: Colors.white,
                                            ),
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: Text(
                                              appText.cancel,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: Text(
                                              appText.continueText,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (!mounted || confirmed != true) return;
                                    await serverNotifier.saveTestConnection();
                                    await authNotifier.logout();
                                    return;
                                  }

                                  if (!context.mounted) return;
                                  await serverNotifier.saveTestConnection();

                                  Navigator.of(context).pushReplacement(
                                    FadeRoute(page: LoginScreen()),
                                  );
                                },
                                borderRadius: BorderRadius.circular(15),
                              ),

                              const SizedBox(height: 25),

                              // ── Status card: fade + slide (anim 5) ─────────────
                              // Icon & message cross-fade when status changes
                              FadeTransition(
                                opacity: _statusFade,
                                child: SlideTransition(
                                  position: _statusSlide,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 350),
                                    curve: Curves.easeInOut,
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      border: userMessageBorder,
                                      color: userMessageBackgroundColor,
                                    ),
                                    child: Row(
                                      children: [
                                        // Icon cross-fades between states
                                        AnimatedSwitcher(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          transitionBuilder: (child, anim) =>
                                              ScaleTransition(
                                                scale: anim,
                                                child: child,
                                              ),
                                          child: KeyedSubtree(
                                            key: ValueKey(
                                              serverInfo.testStatus,
                                            ),
                                            child: userIcon,
                                          ),
                                        ),

                                        const SizedBox(width: 8),

                                        // Message cross-fades between states
                                        Expanded(
                                          child: AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 300,
                                            ),
                                            child: KeyedSubtree(
                                              key: ValueKey(
                                                serverInfo.testStatus,
                                              ),
                                              child: userMessage,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              AnimatedBuilder(
                animation: _urlFocusNode,
                builder: (context, child) {
                  if (_urlFocusNode.hasFocus) return const SizedBox.shrink();

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        Text(
                          appText.dmsAppVersion,
                          style: textTheme.bodySmall!.copyWith(
                            color: dimColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'v$_appVersion (Stable)',
                          style: textTheme.bodySmall!.copyWith(
                            color: dimColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

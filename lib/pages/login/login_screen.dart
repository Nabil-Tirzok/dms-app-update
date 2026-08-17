import 'package:dio/dio.dart';
import 'dart:math' as math;
import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/pages/login/login_loader.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/header_painter.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();
  bool passwordObscureText = true;
  bool isInputFieldEnabled = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_isLoading) return;

    final userId = _userIdController.text.trim();
    final password = _passwordController.text.trim();
    if (userId.isEmpty || password.isEmpty) {
      CustomSnackBar.showWarning(
        context,
        'Please enter both User ID and Password',
        showCloseIcon: true,
      );
      return;
    }

    setState(() => _isLoading = true);
    String? errorMessage;
    try {
      final authNotifier = ref.read(authProvider.notifier);
      await authNotifier.login(userId, password);
      if (!mounted) return;
      final authInfo = ref.read(authProvider);
      errorMessage = authInfo.message;
      CustomSnackBar.showSuccess(
        context,
        'Login successful! Welcome back.',
        duration: const Duration(seconds: 2),
      );
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginLoader()),
        );
      }
    } on DioException catch (e) {
      if (!mounted) return;
      errorMessage = 'Login failed. Please try again.';

      if (e.response?.statusCode == 401) {
        errorMessage = 'Invalid User ID or Password';
      } else if (e.response?.statusCode == 500) {
        errorMessage = 'Server error. Please try again later.';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Connection timeout. Check your internet.';
      } else if (e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Server is taking too long to respond.';
      } else if (e.type == DioExceptionType.unknown) {
        errorMessage = 'No internet connection.';
      }

      CustomSnackBar.showError(
        context,
        errorMessage,
        actionLabel: 'Retry',
        onActionPressed: () => _handleLogin(),
        showCloseIcon: true,
        duration: const Duration(seconds: 5),
      );
      debugPrint("some error happened while fetching login data {$e}");
    } catch (e) {
      if (!mounted) return;
      CustomSnackBar.showError(
        context,
        'An unexpected error occurred',
        actionLabel: 'Retry',
        onActionPressed: () => _handleLogin(),
        showCloseIcon: true,
      );
      debugPrint("errors with data load {$e}");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final heightRatio = screenSize.height / Constants.baseScreenHeight;
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    final headerHeight = heightRatio * 160 + 150;
    final serverInfo = ref.watch(serverProvider);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Stack(
          children: [
            // Header curve background - stays fixed
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: HeaderCurve(
                color: Color(0xFFE8F0FE),
                height: heightRatio * 235,
                startYPercent: .75,
                curveDepthPercent: .13,
                direction: CurveDirection.down,
              ),
            ),

            // Scrollable content
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          SizedBox(
                            height: headerHeight,
                            child: Column(
                              children: [
                                SizedBox(height: heightRatio * 75),
                                _AnimatedLoginLogo(
                                  child: CircleAvatar(
                                    radius: 45,
                                    backgroundColor: Colors.transparent,
                                    child: RoundedCachedImage(
                                      imageUrl:
                                          ref.read(serverProvider).logoUrl ??
                                          '',
                                      showAppIcon: true,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 28),
                                ShaderMask(
                                  blendMode: BlendMode.srcIn,
                                  shaderCallback: (Rect bounds) {
                                    return LinearGradient(
                                      colors: [
                                        Color(0xFF1A0F5A), // deep indigo
                                        Color(0xFF3A2FA3), // mid purple-blue
                                        Color(0xFF1E6BFF), // bright blue
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ).createShader(bounds);
                                  },
                                  child: Text(
                                    serverInfo.companyName ?? appText.unknown,
                                    style: textTheme.headlineLarge!.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Smart Distribution. Faster Sales.",
                                  style: textTheme.bodyLarge!.copyWith(
                                    fontSize: 14,
                                    color: colorScheme.tertiaryFixed,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  appText.loginUserId,
                                  style: textTheme.bodyLarge!.copyWith(
                                    fontSize: 16,
                                    color: colorScheme.tertiaryFixed,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 5),
                                // Email field
                                AppTextField(
                                  hint: appText.loginUserIdHint,
                                  hintColor: colorScheme.onTertiaryFixedVariant,
                                  hintSize: 16,
                                  hintFontWeight: FontWeight.lerp(
                                    FontWeight.w500,
                                    FontWeight.w600,
                                    0.45,
                                  )!,
                                  focusedBorderColor: colorScheme.tertiaryFixed,
                                  textColor: colorScheme.tertiaryFixed,
                                  textFontWeight: FontWeight.w600,
                                  textFontSize: 16,
                                  controller: _userIdController,
                                  prefixIcon: Icon(
                                    Icons.person_2_outlined,
                                    color: colorScheme.tertiaryFixed,
                                  ),
                                  iconSize: 32,
                                  height: 50,
                                  borderWidth: 1.5,
                                  borderRadius: 20,
                                  enabled: isInputFieldEnabled,
                                  focusedBorderWidth: 2.5,
                                ),

                                const SizedBox(height: 10),
                                Text(
                                  appText.loginPassword,
                                  style: textTheme.bodyLarge!.copyWith(
                                    fontSize: 16,
                                    color: colorScheme.tertiaryFixed,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                SizedBox(height: 5),
                                AppTextField(
                                  hint: appText.loginPasswordHint,
                                  hintColor: colorScheme.onTertiaryFixedVariant,
                                  hintSize: 16,
                                  hintFontWeight: FontWeight.lerp(
                                    FontWeight.w500,
                                    FontWeight.w600,
                                    0.45,
                                  )!,
                                  focusedBorderColor: colorScheme.tertiaryFixed,
                                  textColor: colorScheme.tertiaryFixed,
                                  textFontWeight: FontWeight.w600,
                                  textFontSize: 16,
                                  controller: _passwordController,
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    color: colorScheme.tertiaryFixed,
                                  ),
                                  suffixIcon: Icon(
                                    passwordObscureText
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: colorScheme.tertiaryFixed,
                                  ),
                                  suffixIconOnTap: () {
                                    setState(() {
                                      passwordObscureText =
                                          !passwordObscureText;
                                    });
                                  },
                                  iconSize: 32,
                                  height: 50,
                                  borderWidth: 1.5,
                                  borderRadius: 20,
                                  enabled: isInputFieldEnabled,
                                  focusedBorderWidth: 2.5,
                                  obscureText: passwordObscureText,
                                ),

                                // Forgot password
                                // Align(
                                //   alignment: Alignment.centerRight,
                                //   child: TextButton(
                                //     onPressed: () {
                                //       // Handle forgot password
                                //     },
                                //     child: Text(
                                //       appText.loginForgotPassword,
                                //       style: textTheme.bodyLarge!.copyWith(
                                //         fontSize: 15,
                                //         color: colorScheme.tertiaryFixed,
                                //         fontWeight: FontWeight.w600,
                                //       ),
                                //     ),
                                //   ),
                                // ),
                                SizedBox(height: heightRatio * 50),

                                // Login button
                                AppButton(
                                  label: appText.loginLoginButton,
                                  onPressed: () async => _handleLogin(),
                                  loading: _isLoading,
                                  height: 50,
                                  textStyle: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  bgColor: colorScheme.primary,
                                  pressedTextColor:
                                      colorScheme.primaryContainer,
                                  loaderColor: colorScheme.primary,
                                  disabledBgColor: colorScheme.onSurface,
                                ),

                                const SizedBox(height: 24),

                                // Row(
                                //   children: [
                                //     Expanded(
                                //       child: Divider(
                                //         color: colorScheme.outline,
                                //       ),
                                //     ),
                                //     Padding(
                                //       padding: const EdgeInsets.symmetric(
                                //         horizontal: 16,
                                //       ),
                                //       child: Text(
                                //         'or',
                                //         style: textTheme.bodyMedium?.copyWith(
                                //           color: colorScheme.outline,
                                //         ),
                                //       ),
                                //     ),
                                //     Expanded(
                                //       child: Divider(
                                //         color: colorScheme.outline,
                                //       ),
                                //     ),
                                //   ],
                                // ),

                                // const SizedBox(height: 16),

                                // Center(
                                //   child: Text(
                                //     appText.loginHelp,
                                //     textAlign: TextAlign.center,
                                //     style: textTheme.bodyLarge!.copyWith(
                                //       fontSize: 16,
                                //       color: colorScheme.tertiaryFixed
                                //           .withAlpha((.4 * 255).round()),
                                //       fontWeight: FontWeight.w600,
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Center(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Powered by ", style: textTheme.bodyMedium!),

                        Text(
                          "Tirzok Private Limited",
                          style: textTheme.bodyMedium!.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedLoginLogo extends StatefulWidget {
  final Widget child;
  const _AnimatedLoginLogo({required this.child});

  @override
  State<_AnimatedLoginLogo> createState() => _AnimatedLoginLogoState();
}

class _AnimatedLoginLogoState extends State<_AnimatedLoginLogo>
    with TickerProviderStateMixin {
  // ── Entrance (one-shot) ─────────────────────────────────────────────────────
  late final AnimationController _entranceCtrl;
  late final Animation<double> _enterScale;
  late final Animation<double> _enterFade;
  late final Animation<double> _enterSlide;

  // ── Floating hover (loop) ───────────────────────────────────────────────────
  late final AnimationController _floatCtrl;
  late final Animation<double> _float;

  // ── Shine sweep (loop with long pause between sweeps) ──────────────────────
  late final AnimationController _shineCtrl;
  late final Animation<double> _shine;

  @override
  void initState() {
    super.initState();

    // --- Entrance ---
    // Logo drops from slightly above, elastically bounces into place.
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _enterFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceCtrl,
        curve: const Interval(0.0, 0.45, curve: Curves.easeIn),
      ),
    );

    // Slides in from -20px above; easeOutBack gives a gentle overshoot.
    _enterSlide = Tween<double>(begin: -22.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _entranceCtrl,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );

    // Elastic scale: pops from 60% to full size.
    _enterScale = Tween<double>(
      begin: 0.6,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _entranceCtrl, curve: Curves.elasticOut));

    // --- Float ---
    // Gentle ±5 px hover, same feel as the splash screen.
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _float = Tween<double>(
      begin: -5.0,
      end: 5.0,
    ).animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    // --- Shine sweep ---
    // Total cycle: 3.8 s.
    //   25% of the time (~950 ms): shine sweeps left→right.
    //   75% of the time (~2850 ms): shine is off-screen (invisible pause).
    _shineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    )..repeat();

    _shine = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: -1.8, end: 1.8), // sweep across
        weight: 25,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.8), // fully off-screen: pause
        weight: 75,
      ),
    ]).animate(_shineCtrl);

    _entranceCtrl.forward();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    _shineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FadeTransition and ScaleTransition run on the compositor layer —
    // more efficient than manual Opacity/Transform in a rebuild loop.
    return FadeTransition(
      opacity: _enterFade,
      child: ScaleTransition(
        scale: _enterScale,
        child: AnimatedBuilder(
          animation: Listenable.merge([_floatCtrl, _shineCtrl]),
          builder: (context, child) {
            return Transform.translate(
              // Entrance slide + continuous float are added together.
              offset: Offset(0, _enterSlide.value + _float.value),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // The logo itself — untouched.
                  child!,

                  // Diagonal shine overlay, clipped to the same circle.
                  // Invisible while _shine > 1.0, sweeps through on each cycle.
                  ClipOval(
                    child: SizedBox(
                      width: 90, // must match CircleAvatar diameter (radius 45)
                      height: 90,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            // The gradient centre tracks _shine.value.
                            // When value is ±1.8 the gradient is fully off-screen.
                            begin: Alignment(_shine.value - 0.6, -1.0),
                            end: Alignment(_shine.value + 0.6, 1.0),
                            colors: [
                              Colors.white.withOpacity(0.0),
                              Colors.white.withOpacity(0.40),
                              Colors.white.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

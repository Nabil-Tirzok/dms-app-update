import 'dart:io';
import 'package:dms_app/repositories/sale_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';

import 'package:dms_app/providers/auth_provider.dart';

class DownloadPdfButton extends ConsumerStatefulWidget {
  final int orderId;
  const DownloadPdfButton({super.key, required this.orderId});

  @override
  ConsumerState<DownloadPdfButton> createState() => _DownloadPdfButtonState();
}

enum _BtnState { idle, loading, success, error }

class _DownloadPdfButtonState extends ConsumerState<DownloadPdfButton>
    with SingleTickerProviderStateMixin {
  _BtnState _state = _BtnState.idle;

  /// Optional small animation controller for micro-animations (not required)
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onPressed() async {
    // avoid double taps
    if (_state == _BtnState.loading) return;

    setState(() => _state = _BtnState.loading);

    final token = ref.read(authProvider).token;
    final repo = SaleRepo(); // or ref.read(saleRepositoryProvider)

    // call your repo method (it already returns ApiResult<File>)
    final ApiResult<File> result = await repo.downloadSaleOrderPdf(
      token: token,
      orderId: widget.orderId,
    );

    if (!mounted) return;

    if (result.isSuccess && result.data != null) {
      // success
      setState(() => _state = _BtnState.success);

      // show success snackbar (prefer message returned by API if present)
      final successMsg = result.successMessage ?? 'Downloaded successfully';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMsg)));

      // small success animation pause, then open file
      await Future.delayed(const Duration(milliseconds: 600));

      try {
        await OpenFilex.open(result.data!.path);
      } catch (e) {
        // opening failed — notify user
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot open file: ${e.toString()}')),
        );
      }

      // return to idle after brief success state
      await Future.delayed(const Duration(milliseconds: 600));
      if (mounted) setState(() => _state = _BtnState.idle);
    } else {
      // failure — show server's message if provided
      final err = result.errorMessage ?? 'Download failed';
      setState(() => _state = _BtnState.error);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));

      // brief error display then back to idle
      await Future.delayed(const Duration(milliseconds: 900));
      if (mounted) setState(() => _state = _BtnState.idle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, anim) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(scale: anim, child: child),
        );
      },
      child: _buildChild(colorScheme),
    );
  }

  Widget _buildChild(ColorScheme colorScheme) {
    // Keep a fixed size to avoid layout jumps
    const double size = 40;

    switch (_state) {
      case _BtnState.loading:
        return Container(
          key: const ValueKey('loading'),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );

      case _BtnState.success:
        return Container(
          key: const ValueKey('success'),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(Icons.check, color: Colors.green, size: 20),
        );

      case _BtnState.error:
        return Container(
          key: const ValueKey('error'),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.error_outline,
            color: Colors.red.shade700,
            size: 20,
          ),
        );

      case _BtnState.idle:
      default:
        return Material(
          key: const ValueKey('idle'),
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: _onPressed,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                    spreadRadius: 2,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.download_for_offline_sharp,
                color: colorScheme.primary,
                size: 20,
              ),
            ),
          ),
        );
    }
  }
}

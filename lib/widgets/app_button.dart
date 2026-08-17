import 'package:flutter/material.dart';

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool outlined;
  final double width;
  final double height;
  final IconData? icon;
  final Icon? icons;
  final TextStyle? textStyle;

  // Colors (all optional)
  final Color? bgColor;
  final Color? pressedBgColor;
  final Color? disabledBgColor;
  final Color? textColor;
  final Color? pressedTextColor;
  final Color? disabledTextColor;
  final Color? borderColor;
  final Color? pressedBorderColor;
  final Color? disabledBorderColor;
  final double borderWidth;
  final Color loaderColor;
  final BorderRadius borderRadius;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.outlined = false,
    this.width = double.infinity,
    this.height = 48,
    this.icon,
    this.icons,
    this.textStyle,
    this.bgColor,
    this.pressedBgColor,
    this.disabledBgColor,
    this.textColor,
    this.pressedTextColor,
    this.disabledTextColor,
    this.borderColor,
    this.pressedBorderColor,
    this.disabledBorderColor,
    this.borderWidth = 1.5,
    this.loaderColor = Colors.white,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> with TickerProviderStateMixin {
  late AnimationController _scaleController;
  bool _isHovered = false;
  bool _isPressed = false;

  bool get _isDisabled => widget.loading || widget.onPressed == null;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.97,
      upperBound: 1.0,
    );
    _scaleController.value = 1.0;
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (_isDisabled) return;
    setState(() => _isPressed = true);
    _scaleController.reverse();
  }

  void _handleTapUp(TapUpDetails details) {
    if (_isDisabled) return;
    setState(() => _isPressed = false);
    _scaleController.forward();
  }

  void _handleTapCancel() {
    if (_isDisabled) return;
    setState(() => _isPressed = false);
    _scaleController.forward();
  }

  void _handleHover(bool value) {
    if (_isDisabled) return;
    setState(() => _isHovered = value);
  }

  // Color resolution (optimized)
  Color _resolveBgColor() {
    if (_isDisabled) {
      return widget.disabledBgColor ??
          (widget.bgColor ?? const Color(0xFF0A84FF)).withOpacity(0.5);
    }

    if (_isPressed) {
      return widget.pressedBgColor ??
          (widget.bgColor ?? const Color(0xFF0A84FF)).withAlpha(
            (0.85 * 255).round(),
          );
    }

    return widget.bgColor ??
        (widget.outlined ? Colors.transparent : const Color(0xFF0A84FF));
  }

  Color _resolveTextColor() {
    if (_isDisabled) {
      return widget.disabledTextColor ?? const Color(0xFF9E9E9E);
    }

    if (_isPressed) {
      return widget.pressedTextColor ?? widget.textColor ?? Colors.white;
    }

    if (widget.outlined) {
      return widget.textColor ?? widget.borderColor ?? const Color(0xFF0A84FF);
    }

    return widget.textColor ?? Colors.white;
  }

  Color _resolveBorderColor() {
    if (!widget.outlined) return Colors.transparent;

    if (_isDisabled) {
      return (widget.disabledBorderColor ??
              (widget.borderColor ?? const Color(0xFF0A84FF)))
          .withAlpha((0.4 * 255).round());
    }

    if (_isPressed || _isHovered) {
      return (widget.borderColor ?? const Color(0xFF0A84FF)).withAlpha(
        (0.9 * 255).round(),
      );
    }

    return widget.borderColor ?? const Color(0xFF0A84FF);
  }

  @override
  Widget build(BuildContext context) {
    final bg = _resolveBgColor();
    final text = _resolveTextColor();
    final border = _resolveBorderColor();
    final borderWidth = widget.outlined ? widget.borderWidth : 0.0;
    final scale = _scaleController.view;
    final hasLabel = widget.label.trim().isNotEmpty;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: MouseRegion(
        onEnter: (_) => _handleHover(true),
        onExit: (_) => _handleHover(false),
        child: AnimatedBuilder(
          animation: _scaleController,
          builder: (context, child) {
            return Transform.scale(scale: scale.value, child: child);
          },
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: widget.borderRadius,
              border: Border.all(color: border, width: borderWidth),
              boxShadow: (!_isDisabled && !widget.outlined)
                  ? [
                      BoxShadow(
                        color: Colors.black.withAlpha((0.12 * 255).round()),
                        offset: const Offset(0, 6),
                        blurRadius: 15,
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: Colors.black.withAlpha((0.05 * 255).round()),
                        offset: const Offset(0, 3),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isDisabled ? null : widget.onPressed,
                onTapDown: _handleTapDown,
                onTapUp: _handleTapUp,
                onTapCancel: _handleTapCancel,
                onHover: _handleHover,
                borderRadius: widget.borderRadius,
                splashColor: text.withAlpha((0.12 * 255).round()),
                highlightColor: text.withAlpha((0.06 * 255).round()),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: hasLabel ? 16 : 0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (widget.icons != null) widget.icons!,

                          if (widget.icon != null)
                            Icon(
                              widget.icon,
                              color: text,
                              size: (widget.textStyle?.fontSize ?? 14) + 4,
                            ),

                          if (hasLabel &&
                              (widget.icon != null || widget.icons != null))
                            const SizedBox(width: 8),

                          if (hasLabel)
                            Flexible(
                              child: Text(
                                widget.label,
                                style:
                                    widget.textStyle?.copyWith(color: text) ??
                                    TextStyle(
                                      color: text,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Loading overlay
                    if (widget.loading)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha((0.06 * 255).round()),
                            borderRadius: widget.borderRadius,
                          ),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 5,
                                valueColor: AlwaysStoppedAnimation(
                                  widget.loaderColor,
                                ),
                              ),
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
    );
  }
}

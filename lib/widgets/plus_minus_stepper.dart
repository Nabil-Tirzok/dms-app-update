import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlusMinusStepper extends StatefulWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int? max;
  final double width;
  final double height;
  final double borderRadius;
  final Color backgroundColor;
  final Color buttonColor;
  final Color buttonDisabledColor;
  final Color textColor;
  final double textSize;
  final Border? border;
  final bool enableAutoRepeat;
  final Duration initialDelay;
  final Duration repeatInterval;

  const PlusMinusStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max,
    this.width = 120,
    this.height = 36,
    this.borderRadius = 8,
    this.backgroundColor = Colors.transparent,
    this.buttonColor = Colors.blue,
    this.buttonDisabledColor = Colors.grey,
    this.textColor = Colors.black,
    this.textSize = 16,
    this.border,
    this.enableAutoRepeat = true,
    this.initialDelay = const Duration(milliseconds: 400),
    this.repeatInterval = const Duration(milliseconds: 100),
  });

  @override
  State<PlusMinusStepper> createState() => _PlusMinusStepperState();
}

class _PlusMinusStepperState extends State<PlusMinusStepper> {
  Timer? _delayTimer;
  Timer? _repeatTimer;
  late int _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.value;
  }

  @override
  void didUpdateWidget(covariant PlusMinusStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // sync local value when parent updates externally
    if (widget.value != _currentValue) {
      _currentValue = widget.value;
    }
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }

  void _cancelTimers() {
    _delayTimer?.cancel();
    _delayTimer = null;
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  void _changeBy(int delta) {
    int newValue = _currentValue + delta;

    // enforce min
    if (newValue < widget.min) newValue = widget.min;

    // enforce max only if provided
    if (widget.max != null && newValue > widget.max!) newValue = widget.max!;

    if (newValue != _currentValue) {
      _currentValue = newValue;
      widget.onChanged(newValue);
      setState(() {}); // reflect local currentValue immediately
    }
  }

  Widget _buildButton({
    required IconData icon,
    required bool enabled,
    required int delta,
  }) {
    final color = enabled ? widget.buttonColor : widget.buttonDisabledColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => _changeBy(delta) : null,
      onTapDown: enabled
          ? (_) {
              if (!widget.enableAutoRepeat) return;
              // start repeating after initial delay
              _delayTimer?.cancel();
              _repeatTimer?.cancel();

              _delayTimer = Timer(widget.initialDelay, () {
                _repeatTimer = Timer.periodic(widget.repeatInterval, (_) {
                  _changeBy(delta);
                  // stop if reached bounds: always check min, check max only if set
                  if (_currentValue == widget.min ||
                      (widget.max != null && _currentValue == widget.max)) {
                    _cancelTimers();
                  }
                });
              });
            }
          : null,
      onTapUp: (_) => _cancelTimers(),
      onTapCancel: () => _cancelTimers(),
      child: Container(
        width: widget.height,
        height: widget.height,
        alignment: Alignment.center,
        child: Icon(icon, size: widget.textSize * 0.9, color: color),
      ),
    );
  }

  /// Opens a dialog allowing the user to type an exact integer value.
  Future<void> _showEditDialog() async {
    ThemeData themeData = Theme.of(context);
    final controller = TextEditingController(text: '$_currentValue');

    // choose appropriate input formatter: allow negative numbers only if min < 0
    final inputFormatter = widget.min < 0
        ? <TextInputFormatter>[
            FilteringTextInputFormatter.allow(RegExp(r'-?\d*')),
          ]
        : <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly];

    String? errorText;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            void validateAndSubmit() {
              final text = controller.text.trim();
              if (text.isEmpty) {
                setDialogState(() {
                  errorText = 'Value required';
                });
                return;
              }
              final parsed = int.tryParse(text);
              if (parsed == null) {
                setDialogState(() {
                  errorText = 'Invalid number';
                });
                return;
              }
              if (parsed < widget.min) {
                setDialogState(() {
                  errorText = 'Minimum is ${widget.min}';
                });
                return;
              }
              if (widget.max != null && parsed > widget.max!) {
                setDialogState(() {
                  errorText = 'Maximum is ${widget.max}';
                });
                return;
              }

              // valid → apply
              _currentValue = parsed;
              widget.onChanged(parsed);
              setState(() {});
              Navigator.of(ctx).pop();
            }

            return AlertDialog(
              title: const Text('Enter value'),
              titleTextStyle: themeData.textTheme.titleMedium!.copyWith(
                color: themeData.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    keyboardType: TextInputType.numberWithOptions(
                      signed: widget.min < 0,
                      decimal: false,
                    ),
                    style: themeData.textTheme.bodyMedium!.copyWith(
                      color: themeData.colorScheme.primary,
                    ),
                    inputFormatters: inputFormatter,
                    decoration: InputDecoration(
                      hintText: 'Enter a number',
                      hintStyle: themeData.textTheme.bodySmall!.copyWith(
                        color: themeData.colorScheme.secondaryFixedDim,
                      ),
                      errorText: errorText,
                    ),
                    onSubmitted: (_) => validateAndSubmit(),
                  ),
                  if (widget.min != 0 || widget.max != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Range: ${widget.min}${widget.max != null ? ' — ${widget.max}' : ' — ∞'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).textTheme.bodySmall!.color,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).maybePop(),
                  child: const Text('CANCEL'),
                ),
                TextButton(
                  onPressed: validateAndSubmit,
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final canDecrement = _currentValue > widget.min;
    // if max is not provided, always allow increment; otherwise check bound
    final canIncrement = widget.max == null
        ? true
        : (_currentValue < widget.max!);

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: widget.border,
      ),
      child: Row(
        children: [
          _buildButton(icon: Icons.remove, enabled: canDecrement, delta: -1),
          // make the middle tappable to open keyboard input
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _showEditDialog,
              child: Center(
                child: Text(
                  '$_currentValue',
                  style: TextStyle(
                    color: widget.textColor,
                    fontSize: widget.textSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          _buildButton(icon: Icons.add, enabled: canIncrement, delta: 1),
        ],
      ),
    );
  }
}

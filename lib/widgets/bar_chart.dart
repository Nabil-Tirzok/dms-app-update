import 'package:flutter/material.dart';

class BarChartData {
  final String label;
  final double value;
  final Color? barColor;
  final String? valueLabel;

  BarChartData({
    required this.label,
    required this.value,
    this.barColor,
    this.valueLabel,
  });
}

class AnimatedBarChart extends StatefulWidget {
  final List<BarChartData> data;
  final List<int> selectedIndices;
  final String? title;
  final Color defaultBarColor;
  final Color selectedBarColor;
  final Color selectedGlowColor;
  final double? height;
  final Duration animationDuration;
  final bool showValueLabels;
  final EdgeInsets? padding;

  const AnimatedBarChart({
    super.key,
    required this.data,
    this.selectedIndices = const [],
    this.title,
    this.defaultBarColor = const Color(0xFF5E5CE6),
    this.selectedBarColor = const Color(0xFF60A5FA),
    this.selectedGlowColor = const Color(0xFF2563EB),
    this.height = 300,
    this.animationDuration = const Duration(milliseconds: 1000),
    this.showValueLabels = true,
    this.padding,
  });

  @override
  State<AnimatedBarChart> createState() => _AnimatedBarChartState();
}

class _AnimatedBarChartState extends State<AnimatedBarChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatValue(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      String kValue = (value / 1000).toStringAsFixed(1);
      if (kValue.endsWith('.0')) {
        kValue = kValue.substring(0, kValue.length - 2);
      }
      return '${kValue}k';
    }
    return value.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final bool allZero = widget.data.every((e) => e.value == 0);
    if (widget.data.isEmpty) return const SizedBox();

    double maxValue = widget.data
        .map((e) => e.value)
        .reduce((a, b) => a > b ? a : b);
    double yAxisMax = allZero ? 1 : maxValue * 1.2;
    const int gridLines = 5;
    final double interval = yAxisMax / gridLines;

    final effectivePadding =
        widget.padding ??
        const EdgeInsets.symmetric(horizontal: 5, vertical: 20);

    return Container(
      height: widget.height,
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha((0.05 * 255).round()),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.title != null) ...[
            Text(
              widget.title!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 24),
          ],
          Expanded(
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 28.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(gridLines + 1, (index) {
                      double value = interval * (gridLines - index);
                      return Text(
                        _formatValue(value),
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            const double labelSpace = 30.0;
                            final availableHeight =
                                constraints.maxHeight - labelSpace;

                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                // 2. FIX: Wrap Grid Lines in a SizedBox of availableHeight
                                // and align it to the bottom to match the bar baseline
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: SizedBox(
                                    height: availableHeight,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: List.generate(gridLines + 1, (
                                        index,
                                      ) {
                                        return Container(
                                          height: 1,
                                          color: Colors.grey[200],
                                        );
                                      }),
                                    ),
                                  ),
                                ),

                                // 3. Bars (These already use availableHeight)
                                AnimatedBuilder(
                                  animation: _animation,
                                  builder: (context, child) {
                                    return Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: List.generate(widget.data.length, (
                                        index,
                                      ) {
                                        final item = widget.data[index];
                                        final isSelected =
                                            !allZero &&
                                            widget.selectedIndices.contains(
                                              index,
                                            );

                                        final barHeight =
                                            availableHeight *
                                            (item.value / yAxisMax) *
                                            _animation.value;

                                        return Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 3.0,
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                if (widget.showValueLabels)
                                                  _buildValueLabel(
                                                    item.valueLabel ??
                                                        _formatValue(
                                                          item.value,
                                                        ),
                                                    isSelected,
                                                  ),
                                                const SizedBox(height: 8),
                                                Container(
                                                  height: barHeight.clamp(
                                                    0,
                                                    availableHeight,
                                                  ),
                                                  width: double.infinity,
                                                  decoration: BoxDecoration(
                                                    // ... keep your existing decoration code ...
                                                    gradient: isSelected
                                                        ? LinearGradient(
                                                            begin: Alignment
                                                                .bottomCenter,
                                                            end: Alignment
                                                                .topCenter,
                                                            colors: [
                                                              widget
                                                                  .defaultBarColor,
                                                              widget
                                                                  .defaultBarColor
                                                                  .withAlpha(
                                                                    (0.8 * 255)
                                                                        .round(),
                                                                  ),
                                                              widget
                                                                  .selectedGlowColor
                                                                  .withAlpha(
                                                                    (0.8 * 255)
                                                                        .round(),
                                                                  ),
                                                            ],
                                                            stops: const [
                                                              0.0,
                                                              0.8,
                                                              1.0,
                                                            ],
                                                          )
                                                        : null,
                                                    color: isSelected
                                                        ? null
                                                        : widget
                                                              .defaultBarColor,

                                                    boxShadow: isSelected
                                                        ? [
                                                            BoxShadow(
                                                              color: widget
                                                                  .selectedGlowColor
                                                                  .withAlpha(
                                                                    (0.6 * 255)
                                                                        .round(),
                                                                  ),
                                                              blurRadius: 10,
                                                            ),
                                                          ]
                                                        : null,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }),
                                    );
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                      ),

                      // X-Axis Labels (Positioned below the 0 line)
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: widget.data.map((item) {
                          return Expanded(
                            child: Text(
                              item.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[500],
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValueLabel(String text, bool isSelected) {
    if (isSelected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF4B5563),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 7,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    } else {
      return Text(
        text,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 8,
          fontWeight: FontWeight.w600,
        ),
      );
    }
  }
}

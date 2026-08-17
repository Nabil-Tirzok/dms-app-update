import 'package:flutter/material.dart';

class TimePicker extends StatefulWidget {
  final Widget title;
  final ValueChanged<TimeOfDay?> onTimeSelected;
  final TimeOfDay? initialTime;

  const TimePicker({
    super.key,
    required this.title,
    required this.onTimeSelected,
    this.initialTime,
  });

  @override
  State<TimePicker> createState() => _TimePickerState();
}

class _TimePickerState extends State<TimePicker> {
  TimeOfDay? selectedTime;

  @override
  void initState() {
    super.initState();
    selectedTime = widget.initialTime;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSecondaryContainer,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        widget.title,
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final tv = selectedTime ?? widget.initialTime ?? TimeOfDay.now();

            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: tv,
              builder: (context, child) {
                final cs = Theme.of(context).colorScheme;

                return MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(alwaysUse24HourFormat: false),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: cs.copyWith(
                        primary: cs.primary,
                        onPrimary: cs.onPrimary,
                        surface: cs.surface,
                        onSurface: cs.onSurface,
                      ),
                      timePickerTheme: TimePickerThemeData(
                        dialBackgroundColor: cs.surface,
                        dialHandColor: cs.primary,
                        dialTextColor: cs.onSecondaryContainer,

                        hourMinuteTextColor: WidgetStateColor.resolveWith((
                          states,
                        ) {
                          if (states.contains(WidgetState.selected)) {
                            return cs.onPrimary;
                          }
                          return cs.onSecondaryContainer;
                        }),

                        hourMinuteColor: WidgetStateColor.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return cs.primary;
                          }
                          return cs.surface;
                        }),

                        dayPeriodColor: WidgetStateColor.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return cs.primary;
                          }
                          return cs.surface;
                        }),

                        dayPeriodTextColor: WidgetStateColor.resolveWith((
                          states,
                        ) {
                          if (states.contains(WidgetState.selected)) {
                            return cs.onPrimary;
                          }
                          return cs.onSecondaryContainer;
                        }),

                        dayPeriodShape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        dayPeriodBorderSide: BorderSide(
                          color: cs.outlineVariant,
                          width: 1,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      textTheme: Theme.of(context).textTheme.apply(
                        bodyColor: cs.primary,
                        displayColor: cs.primary,
                      ),
                    ),
                    child: child!,
                  ),
                );
              },
            );

            if (picked != null) {
              setState(() {
                selectedTime = picked;
              });
              widget.onTimeSelected(picked);
              FocusScope.of(context).unfocus();
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Theme.of(context).colorScheme.outline),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedTime == null
                      ? "-:--"
                      : MaterialLocalizations.of(context).formatTimeOfDay(
                          selectedTime!,
                          alwaysUse24HourFormat: false,
                        ),
                  style:
                      textStyle?.copyWith(fontSize: 16) ??
                      const TextStyle(fontSize: 16),
                ),
                Icon(
                  Icons.access_time_outlined,
                  color: Theme.of(context).colorScheme.onSecondaryContainer
                      .withAlpha((0.8 * 255).round()),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

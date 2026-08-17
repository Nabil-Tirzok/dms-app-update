import 'package:dms_app/utils/intl_utils.dart';
import 'package:flutter/material.dart';

class DatePicker extends StatefulWidget {
  final Text title;
  final Text placeHolder;
  final double? height;
  final TextStyle datePickertextStyle;
  final TextStyle selectedDateTextStyle;
  final String? dateFormat;
  final bool isMandatory;
  final ValueChanged<DateTime?> onDateSelected;

  const DatePicker({
    super.key,
    required this.title,
    this.placeHolder = const Text(
      "Select date",
      style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
    ),
    this.height,
    this.dateFormat,
    this.datePickertextStyle = const TextStyle(
      fontSize: 16,
      color: Colors.black87,
    ),
    this.selectedDateTextStyle = const TextStyle(
      fontSize: 16,
      color: Colors.black87,
    ),
    this.isMandatory = false,
    required this.onDateSelected,
  });

  @override
  State<DatePicker> createState() => _DatePickerState();
}

class _DatePickerState extends State<DatePicker> {
  DateTime? selectedDate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.title,
            if (widget.isMandatory)
              const Text(
                ' *',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),

        const SizedBox(height: 8),

        GestureDetector(
          onTap: () async {
            final DateTime? date = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              builder: (context, child) {
                final colorScheme = Theme.of(context).colorScheme;

                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: Theme.of(context).colorScheme.copyWith(
                      surface: Colors.white,
                      onSurface: Colors.black,
                      onSurfaceVariant: Colors.black87,
                      primary: colorScheme.primary,
                      onPrimary: Colors.white,
                      outline: Colors.black45,
                      inverseSurface: Colors.black87,
                      inversePrimary: Colors.blue,
                    ),
                    textTheme: Theme.of(context).textTheme.apply(
                      bodyColor: Colors.black,
                      displayColor: Colors.black,
                    ),
                  ),
                  child: child!,
                );
              },
            );

            if (date != null) {
              setState(() {
                selectedDate = date;
                widget.onDateSelected(date);
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            height: widget.height,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                selectedDate == null
                    ? widget.placeHolder
                    : Text(
                        widget.dateFormat == null
                            ? _formatDate(selectedDate!)
                            : IntlUtils.formatHumanReadableTimeFromString(
                                selectedDate,
                                widget.dateFormat,
                              )!,
                        style: widget.selectedDateTextStyle,
                      ),
                Icon(
                  Icons.calendar_today,
                  color: Colors.grey.shade700,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day} ${_monthName(date.month)}, ${date.year}";
  }

  String _monthName(int m) {
    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];
    return months[m - 1];
  }
}

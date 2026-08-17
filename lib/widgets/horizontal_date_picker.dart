import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HorizontalDatePicker extends StatefulWidget {
  final DateTime? initialDate;
  final ValueChanged<DateTime>? onDateSelected;
  final int daysBeforeToday;
  final int daysAfterToday;

  const HorizontalDatePicker({
    super.key,
    this.initialDate,
    this.onDateSelected,
    this.daysBeforeToday = 30,
    this.daysAfterToday = 30,
  });

  @override
  State<HorizontalDatePicker> createState() => _HorizontalDatePickerState();
}

class _HorizontalDatePickerState extends State<HorizontalDatePicker> {
  late DateTime _selectedDate;
  late ScrollController _scrollController;
  late List<DateTime> _dates;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _scrollController = ScrollController();
    _generateDates();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelectedDate(animate: false);
    });
  }

  void _generateDates() {
    final today = DateTime.now();
    _dates = [];

    for (int i = widget.daysBeforeToday; i > 0; i--) {
      _dates.add(today.subtract(Duration(days: i)));
    }

    _dates.add(today);

    for (int i = 1; i <= widget.daysAfterToday; i++) {
      _dates.add(today.add(Duration(days: i)));
    }
  }

  void _scrollToSelectedDate({bool animate = true}) {
    final index = _dates.indexWhere(
      (date) =>
          date.year == _selectedDate.year &&
          date.month == _selectedDate.month &&
          date.day == _selectedDate.day,
    );

    if (index != -1) {
      final double offset =
          (index * 70.0) - (MediaQuery.of(context).size.width / 2) + 35;

      if (animate) {
        _scrollController.animateTo(
          offset.clamp(0, _scrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        _scrollController.jumpTo(
          offset.clamp(0, _scrollController.position.maxScrollExtent),
        );
      }
    }
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  bool _isToday(DateTime date) {
    final today = DateTime.now();
    return _isSameDay(date, today);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.05 * 255).round()),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        itemCount: _dates.length,
        itemBuilder: (context, index) {
          final date = _dates[index];
          final isSelected = _isSameDay(date, _selectedDate);
          final isCurrentDay = _isToday(date);

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate = date;
              });
              _scrollToSelectedDate();
              widget.onDateSelected?.call(date);
            },
            child: Container(
              width: 60,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary
                    : isCurrentDay
                    ? colorScheme.primaryContainer.withAlpha(
                        (0.3 * 255).round(),
                      )
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: isCurrentDay && !isSelected
                    ? Border.all(
                        color: colorScheme.primary.withAlpha(
                          (0.5 * 255).round(),
                        ),
                        width: 1,
                      )
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date),
                    style: textTheme.bodySmall!.copyWith(
                      color: isSelected
                          ? colorScheme.onPrimary
                          : colorScheme.onSecondaryContainer.withAlpha(
                              (.5 * 255).round(),
                            ),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: textTheme.titleLarge!.copyWith(
                      color: isSelected
                          ? colorScheme.onPrimary
                          : isCurrentDay
                          ? colorScheme.primary
                          : colorScheme.onSecondaryContainer.withAlpha(
                              (.5 * 255).round(),
                            ),
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}

class DatePickerExample extends StatefulWidget {
  const DatePickerExample({super.key});

  @override
  State<DatePickerExample> createState() => _DatePickerExampleState();
}

class _DatePickerExampleState extends State<DatePickerExample> {
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Date Picker Example')),
      body: Column(
        children: [
          HorizontalDatePicker(
            initialDate: DateTime.now(),
            daysBeforeToday: 30,
            daysAfterToday: 30,
            onDateSelected: (date) {
              setState(() {
                _selectedDate = date;
              });
            },
          ),
          const SizedBox(height: 20),
          if (_selectedDate != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Selected: ${DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate!)}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

enum TimelineStatus { completed, rejected, pending, inProgress }

class StatusStyle {
  final Color accentColor;
  final Color backgroundColor;
  final IconData icon;

  StatusStyle({
    required this.accentColor,
    required this.backgroundColor,
    required this.icon,
  });
}

class TimelineStepModel {
  final Text title;
  final Text timestamp;
  final String? actor;
  final TimelineStatus status;
  final Color connectingLineColor;
  final StatusStyle? statusStyle;

  TimelineStepModel({
    required this.title,
    required this.timestamp,
    this.actor,
    required this.status,
    this.connectingLineColor = const Color(0xFF96919F),
    this.statusStyle,
  });
}

class TimelineTree extends StatelessWidget {
  final List<TimelineStepModel> steps;

  const TimelineTree({super.key, required this.steps});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: steps.length,
      itemBuilder: (context, index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;

        return _TimelineTile(step: step, isLast: isLast);
      },
    );
  }
}

class _TimelineTile extends StatelessWidget {
  final TimelineStepModel step;
  final bool isLast;

  const _TimelineTile({required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColors = step.statusStyle ?? _getStatusColors(step.status);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Tracker Node & Connecting Line
          SizedBox(
            width: 28,
            child: Column(
              children: [
                // Soft Circular Node with Icon
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: statusColors.backgroundColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: statusColors.accentColor.withAlpha(
                        (0.35 * 255).round(),
                      ),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    statusColors.icon,
                    size: 14,
                    color: statusColors.accentColor,
                  ),
                ),

                // Connecting Line
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: step.connectingLineColor,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // 2. Timeline Step Info
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Step Title
                      step.title,
                    ],
                  ),
                  const SizedBox(height: 4),

                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: step.timestamp.style?.color,
                      ),
                      const SizedBox(width: 4),
                      step.timestamp,
                    ],
                  ),

                  // Timestamp
                  if (step.actor != null)
                    Text(
                      step.actor!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.secondaryFixedDim,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  StatusStyle _getStatusColors(TimelineStatus status) {
    switch (status) {
      case TimelineStatus.completed:
        return StatusStyle(
          accentColor: const Color(0xFF10B981),
          backgroundColor: const Color(0xFFD1FAE5),
          icon: Icons.check_rounded,
        );
      case TimelineStatus.rejected:
        return StatusStyle(
          accentColor: const Color(0xFFEF4444),
          backgroundColor: const Color(0xFFFEE2E2),
          icon: Icons.close_rounded,
        );
      case TimelineStatus.inProgress:
        return StatusStyle(
          accentColor: const Color(0xFF3B82F6),
          backgroundColor: const Color(0xFFDBEAFE),
          icon: Icons.autorenew_rounded,
        );
      case TimelineStatus.pending:
        return StatusStyle(
          accentColor: const Color(0xFFF59E0B),
          backgroundColor: const Color(0xFFFEF3C7),
          icon: Icons.more_horiz_rounded,
        );
    }
  }
}

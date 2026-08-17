import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/attendance_info.dart';
import 'package:dms_app/pages/attendance/attendance_history.dart';
import 'package:dms_app/providers/attendance_provider.dart';
import 'package:dms_app/services/notification_scheduler_service.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/services/location_service.dart';
import 'package:dms_app/utils/notification_tasks.dart';
import 'package:dms_app/utils/pick_image.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/current_location_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class DailyAttendance extends ConsumerStatefulWidget {
  const DailyAttendance({super.key});

  @override
  ConsumerState<DailyAttendance> createState() => _DailyAttendanceState();
}

class _DailyAttendanceState extends ConsumerState<DailyAttendance>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _locationService = LocationService();
  bool _isLocationServiceEnabled = false;
  bool _checkInCheckOutTrigger = false;
  bool _checkInApiCalled = false;
  XFile? image;

  String _loadingMessage = '';
  double _progress = 0.0;
  AnimationController? _pulseController;
  Animation<double>? _pulseAnimation;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Setup pulse animation for loading indicator
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController!, curve: Curves.easeInOut),
    );
    _checkLocationService();
  }

  Future<void> _checkLocationService() async {
    final enabled = await _locationService.isLocationServiceEnabled();
    if (mounted) {
      setState(() => _isLocationServiceEnabled = enabled);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkLocationService();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseController?.dispose();
    super.dispose();
  }

  void _updateLoadingProgress(String message, double progress) {
    if (mounted) {
      setState(() {
        _loadingMessage = message;
        _progress = progress;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final locationService = LocationService();
    final attendanceInfo = ref.watch(getTodayAttendanceProvider);
    AppLocalizations appText = AppLocalizations.of(context)!;

    return WillPopScope(
      onWillPop: () async {
        // Prevent back navigation during check-in/out process
        if (_checkInApiCalled) {
          CustomSnackBar.showInfo(
            context,
            'Please wait, processing your attendance...',
          );
          return false; // Prevent navigation
        }
        return true; // Allow navigation
      },
      child: Scaffold(
        backgroundColor: themeData.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            appText.dailyAttendanceTitle,
            style: textTheme.headlineMedium!.copyWith(
              color: colorScheme.primary,
              fontSize: 18,
            ),
          ),
          backgroundColor: themeData.scaffoldBackgroundColor,
          leadingWidth: 56,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: colorScheme.primary),
            onPressed: _checkInApiCalled
                ? () {
                    CustomSnackBar.showInfo(
                      context,
                      'Please wait, processing your attendance...',
                    );
                  }
                : () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  child: attendanceInfo.when(
                    data: (data) {
                      return Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              border: Border.all(
                                color: colorScheme.onSurface,
                                width: 1,
                              ),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            child:
                                data.checkinStatus ==
                                    CheckinStatus.notCheckedInToday
                                ? _notCheckInContainer(
                                    appText,
                                    colorScheme,
                                    textTheme,
                                  )
                                : _checkInContainer(
                                    colorScheme,
                                    textTheme,
                                    data,
                                  ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _isLocationServiceEnabled
                                  ? colorScheme.tertiaryFixedDim.withAlpha(
                                      (.6 * 255).round(),
                                    )
                                  : colorScheme.error.withAlpha(
                                      (.2 * 255).round(),
                                    ),
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _isLocationServiceEnabled
                                    ? Icon(
                                        Icons.location_on_outlined,
                                        color: colorScheme.tertiaryFixed,
                                      )
                                    : Icon(
                                        Icons.warning_amber,
                                        color: colorScheme.error,
                                      ),
                                const SizedBox(width: 5),
                                Text(
                                  _isLocationServiceEnabled
                                      ? appText.dailyAttendanceGpsTracking
                                      : appText.dailyAttendanceEnableGps,
                                  style: _isLocationServiceEnabled
                                      ? textTheme.bodySmall!.copyWith(
                                          color: colorScheme.tertiaryFixed,
                                        )
                                      : textTheme.bodySmall!.copyWith(
                                          color: colorScheme.error,
                                          fontWeight: FontWeight.w700,
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildCheckIn(
                            colorScheme,
                            textTheme,
                            data,
                            locationService,
                            _checkInApiCalled,
                            appText,
                          ),
                          const SizedBox(height: 20),
                          _checkInCheckOutTrigger
                              ? CompactLocationDisplay(
                                  locationService: locationService,
                                  height: 280,
                                  width: double.infinity,
                                  onMapLoaded: (mapLoaded) async {
                                    if (!mapLoaded || !mounted) return;

                                    setState(() {
                                      _checkInApiCalled = true;
                                    });

                                    try {
                                      // Step 1: Getting location
                                      _updateLoadingProgress(
                                        'Getting your location...',
                                        0.2,
                                      );
                                      await Future.delayed(
                                        const Duration(milliseconds: 300),
                                      );

                                      if (!mounted) return;

                                      final position = await locationService
                                          .getCurrentPosition();

                                      if (position != null &&
                                          image != null &&
                                          mounted) {
                                        // Step 2: Processing
                                        _updateLoadingProgress(
                                          'Processing attendance...',
                                          0.5,
                                        );
                                        await Future.delayed(
                                          const Duration(milliseconds: 200),
                                        );

                                        if (!mounted) return;

                                        // Call check in/out API
                                        final apiResult = await ref.read(
                                          checkInOrOutProvider((
                                            lat: position.latitude,
                                            long: position.longitude,
                                            image: image,
                                          )).future,
                                        );

                                        if (!mounted) return;

                                        // Step 3: Updating
                                        _updateLoadingProgress(
                                          'Updating records...',
                                          0.8,
                                        );
                                        await Future.delayed(
                                          const Duration(milliseconds: 200),
                                        );

                                        if (!mounted) return;

                                        if (apiResult.isSuccess) {
                                          _updateLoadingProgress(
                                            'Almost done...',
                                            0.95,
                                          );

                                          // Refresh attendance data
                                          ref.invalidate(
                                            getTodayAttendanceProvider,
                                          );
                                          ref.invalidate(
                                            attendanceListProvider,
                                          );

                                          if (!mounted) return;

                                          // Get updated attendance info
                                          final attendanceInfo = await ref.read(
                                            getTodayAttendanceProvider.future,
                                          );

                                          if (!mounted) return;

                                          if (attendanceInfo.checkinStatus ==
                                              CheckinStatus.checkedIn) {
                                            if (mounted) {
                                              CustomSnackBar.showSuccess(
                                                context,
                                                'Checked in successfully!',
                                              );
                                            }
                                          } else if (attendanceInfo
                                                  .checkinStatus ==
                                              CheckinStatus.checkedOut) {
                                            if (mounted) {
                                              CustomSnackBar.showSuccess(
                                                context,
                                                'Checked out successfully!',
                                              );
                                            }
                                          }

                                          _updateLoadingProgress(
                                            'Complete!',
                                            1.0,
                                          );
                                        } else {
                                          if (mounted) {
                                            CustomSnackBar.showError(
                                              context,
                                              apiResult.errorMessage ??
                                                  'Failed to update attendance',
                                            );
                                          }
                                        }
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        CustomSnackBar.showError(
                                          context,
                                          'Failed to update attendance',
                                        );
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() {
                                          _checkInApiCalled = false;
                                          _checkInCheckOutTrigger = false;
                                          _loadingMessage = '';
                                          _progress = 0.0;
                                        });
                                      }
                                    }
                                  },
                                )
                              : Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: colorScheme.surface,
                                    border: Border.all(
                                      color: colorScheme.onSurface,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Column(
                                    children: [
                                      Image.asset(
                                        Constants.mapPlaceholderImage,
                                      ),
                                      data.checkinStatus ==
                                              CheckinStatus.checkedOut
                                          ? Text(
                                              appText
                                                  .dailyAttendanceLastCheckOut,
                                              style: textTheme.bodyMedium!
                                                  .copyWith(
                                                    color: colorScheme
                                                        .onSecondaryContainer,
                                                  ),
                                            )
                                          : Text(
                                              appText
                                                  .dailyAttendanceLastCheckIn,
                                              style: textTheme.bodyMedium!
                                                  .copyWith(
                                                    color: colorScheme
                                                        .onSecondaryContainer,
                                                  ),
                                            ),
                                      data.checkinStatus ==
                                              CheckinStatus.checkedOut
                                          ? Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "${data.checkoutLatitude}",
                                                  style: textTheme.bodySmall!
                                                      .copyWith(
                                                        color: colorScheme
                                                            .tertiaryFixed,
                                                      ),
                                                ),
                                                Text(
                                                  " | ",
                                                  style: textTheme.bodySmall!
                                                      .copyWith(
                                                        color: colorScheme
                                                            .tertiaryFixed,
                                                      ),
                                                ),
                                                Text(
                                                  "${data.checkoutLongitude}",
                                                  style: textTheme.bodySmall!
                                                      .copyWith(
                                                        color: colorScheme
                                                            .tertiaryFixed,
                                                      ),
                                                ),
                                              ],
                                            )
                                          : Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "${data.checkinLatitude}",
                                                  style: textTheme.bodySmall!
                                                      .copyWith(
                                                        color: colorScheme
                                                            .tertiaryFixed,
                                                      ),
                                                ),
                                                Text(
                                                  " | ",
                                                  style: textTheme.bodySmall!
                                                      .copyWith(
                                                        color: colorScheme
                                                            .tertiaryFixed,
                                                      ),
                                                ),
                                                Text(
                                                  "${data.checkinLongitude}",
                                                  style: textTheme.bodySmall!
                                                      .copyWith(
                                                        color: colorScheme
                                                            .tertiaryFixed,
                                                      ),
                                                ),
                                              ],
                                            ),
                                      data.checkinStatus ==
                                              CheckinStatus.checkedOut
                                          ? Text(
                                              "${data.checkoutAddress}",
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodySmall!
                                                  .copyWith(
                                                    color: colorScheme
                                                        .tertiaryFixed,
                                                  ),
                                              textAlign: TextAlign.center,
                                            )
                                          : Text(
                                              data.checkinAddress,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodySmall!
                                                  .copyWith(
                                                    color: colorScheme
                                                        .tertiaryFixed,
                                                  ),
                                              textAlign: TextAlign.center,
                                            ),
                                    ],
                                  ),
                                ),

                          data.checkinStatus == CheckinStatus.notCheckedInToday
                              ? const SizedBox.shrink()
                              : _recentAttendance(
                                  appText,
                                  colorScheme,
                                  textTheme,
                                ),

                          const SizedBox(height: 20),

                          AppButton(
                            label: appText.dailyAttendanceViewFullHistory,
                            onPressed: () {
                              Navigator.of(context).push(
                                FadeRoute(page: const AttendanceHistory()),
                              );
                            },
                            bgColor: colorScheme.primary,
                            borderRadius: BorderRadius.circular(25),
                          ),

                          const SizedBox(height: 20),
                        ],
                      );
                    },
                    loading: () => const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, stack) =>
                        Text(appText.dailyAttendanceErrorLoadingData),
                  ),
                ),
              ),

              // Enhanced Loading Overlay
              if (_checkInApiCalled && _pulseAnimation != null)
                Container(
                  color: Colors.black.withOpacity(0.7),
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 40),
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Animated check/pulse icon
                          ScaleTransition(
                            scale: _pulseAnimation!,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.fingerprint,
                                size: 60,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Progress indicator
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                              tween: Tween<double>(begin: 0, end: _progress),
                              builder: (context, value, _) =>
                                  LinearProgressIndicator(
                                    value: value,
                                    minHeight: 8,
                                    backgroundColor:
                                        colorScheme.surfaceContainerHighest,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      colorScheme.primary,
                                    ),
                                  ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Loading message with fade animation
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _loadingMessage,
                              key: ValueKey<String>(_loadingMessage),
                              style: textTheme.bodyLarge!.copyWith(
                                color: colorScheme.tertiaryFixed,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Progress percentage
                          TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                            tween: Tween<double>(begin: 0, end: _progress),
                            builder: (context, value, _) => Text(
                              '${(value * 100).toInt()}%',
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.primary,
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
    );
  }

  Widget _buildCheckIn(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AttendanceInfo attendanceInfo,
    LocationService locationService,
    bool checkInApiCall,
    AppLocalizations appText,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: checkInApiCall
            ? null
            : () async {
                final file = await imagePickUtils(
                  action: ImagePickAction.camera,
                );

                if (file == null) {
                  CustomSnackBar.showError(
                    context,
                    'No image selected. Please try again.',
                    showCloseIcon: true,
                  );
                  return;
                }

                setState(() {
                  image = file;
                });

                CustomSnackBar.showSuccess(
                  context,
                  'Image captured successfully.',
                );
                if (attendanceInfo.checkinStatus == CheckinStatus.checkedOut ||
                    attendanceInfo.checkinStatus ==
                        CheckinStatus.notCheckedInToday) {
                  await NotificationService().startRepeatingForSeries(
                    series: RepeatingSeries.attendanceSelfie,
                  );
                } else {
                  await NotificationService().stopRepeatingForSeries(
                    RepeatingSeries.attendanceSelfie,
                  );
                }

                bool enabled = await locationService.isLocationServiceEnabled();
                if (!enabled) {
                  final opened = await locationService.openLocationSettings();
                  if (opened) {
                    CustomSnackBar.showInfo(
                      context,
                      'Opened location settings. Please enable GPS and return.',
                      showCloseIcon: true,
                    );
                    return;
                  } else {
                    CustomSnackBar.showError(
                      context,
                      'Could not open location settings.',
                      showCloseIcon: true,
                    );
                    return;
                  }
                }
                setState(() {
                  _checkInCheckOutTrigger = true;
                });
              },
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.tertiaryFixedDim.withAlpha(
            (.6 * 255).round(),
          ),
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.tertiaryFixedDim.withAlpha(
            (.3 * 255).round(),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: colorScheme.secondaryFixedDim.withAlpha(
                (.1 * 255).round(),
              ),
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            attendanceInfo.checkinStatus == CheckinStatus.notCheckedInToday ||
                    attendanceInfo.checkinStatus == CheckinStatus.checkedOut
                ? Icon(
                    Icons.login_rounded,
                    color: colorScheme.primary,
                    size: 30,
                  )
                : Icon(
                    Icons.logout_outlined,
                    color: colorScheme.primary,
                    size: 30,
                  ),
            Text(
              attendanceInfo.checkinStatus == CheckinStatus.checkedOut ||
                      attendanceInfo.checkinStatus ==
                          CheckinStatus.notCheckedInToday
                  ? appText.dailyAttendanceCheckIn
                  : appText.dailyAttendanceCheckOut,
              style: textTheme.bodyLarge!.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notCheckInContainer(
    AppLocalizations appText,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appText.dailyAttendacneNotCheckedIn,
          style: textTheme.bodyLarge!.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          appText.dailyAttendanceNotCheckedInToday,
          style: textTheme.bodySmall!.copyWith(
            color: colorScheme.tertiaryFixed,
          ),
        ),
      ],
    );
  }

  Widget _checkInContainer(
    ColorScheme colorScheme,
    TextTheme textTheme,
    AttendanceInfo attendanceInfo,
  ) {
    DateTime? date;
    String? statusString;
    if (attendanceInfo.checkinStatus == CheckinStatus.checkedOut) {
      statusString = "Out";
      date = attendanceInfo.checkOut;
    } else {
      statusString = "In";
      date = attendanceInfo.checkIn;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Checked $statusString at ${IntlUtils.formatHumanReadableTime(date)}",
          style: textTheme.bodyLarge!.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          "Working: ${attendanceInfo.presentTime ?? "--:--"}",
          style: textTheme.bodySmall!.copyWith(
            color: colorScheme.secondaryFixedDim,
          ),
        ),
      ],
    );
  }

  Widget _recentAttendance(
    AppLocalizations appText,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final attendanceList = ref.watch(
      attendanceListProvider((startDate: null, endDate: null, limit: 3)),
    );
    if (attendanceList.items.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            appText.dailyAttendanceRecentAttendance,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: attendanceList.items.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final attendance = attendanceList.items[index];

            return TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 400 + (index * 150)),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: Curves.elasticOut,
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  alignment: Alignment.centerLeft,
                  child: Transform.rotate(
                    angle: (1 - value) * 0.1,
                    child: child,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 15,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha((0.08 * 255).round()),
                      blurRadius: 12,
                      spreadRadius: 1,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${attendance.recordRefDate?.isNotEmpty == true ? attendance.recordRefDate : "-"}',
                                style: textTheme.bodyLarge!.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                decoration: BoxDecoration(
                                  color: attendance.workStatus?.color.withAlpha(
                                    (0.2 * 255).round(),
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10.0,
                                  vertical: 5.0,
                                ),
                                child: Text(
                                  '${attendance.workStatus?.displayValue}',
                                  style: textTheme.bodySmall!.copyWith(
                                    color: attendance.workStatus?.color,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _infoItem(
                                icon: Icons.login,
                                iconColor: Colors.teal.shade600,
                                text:
                                    IntlUtils.formatHumanReadableTime(
                                      attendance.checkIn,
                                    ) ??
                                    "--:--",
                                colorScheme: colorScheme,
                                textTheme: textTheme,
                              ),
                              _infoItem(
                                icon: Icons.logout,
                                iconColor: Colors.orange.shade600,
                                text:
                                    IntlUtils.formatHumanReadableTime(
                                      attendance.checkOut,
                                    ) ??
                                    "--:--",
                                colorScheme: colorScheme,
                                textTheme: textTheme,
                              ),
                              _infoItem(
                                icon: Icons.watch_later_outlined,
                                iconColor: Colors.deepPurple.shade600,
                                text: attendance.presentTime ?? "--:--",
                                colorScheme: colorScheme,
                                textTheme: textTheme,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _infoItem({
    required IconData icon,
    required Color iconColor,
    required String text,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 6),
        Text(
          text,
          style: textTheme.bodyMedium!.copyWith(
            color: colorScheme.tertiaryFixed,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en')
  ];

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get chooseLanguage;

  /// No description provided for @selectYourPreferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language'**
  String get selectYourPreferredLanguage;

  /// No description provided for @bangla.
  ///
  /// In en, this message translates to:
  /// **'বাংলা (Bangla)'**
  String get bangla;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'চালিয়ে যান'**
  String get continueAction;

  /// No description provided for @changeLanguageFromSettings.
  ///
  /// In en, this message translates to:
  /// **'You can change language anytime from Settings'**
  String get changeLanguageFromSettings;

  /// No description provided for @loginUserId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get loginUserId;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginUserIdHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your user ID'**
  String get loginUserIdHint;

  /// No description provided for @loginPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your Password'**
  String get loginPasswordHint;

  /// No description provided for @loginHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help? Contact your Admin'**
  String get loginHelp;

  /// No description provided for @loginLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginLoginButton;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get loginForgotPassword;

  /// No description provided for @loginLoaderCheckingRole.
  ///
  /// In en, this message translates to:
  /// **'Checking User Role...'**
  String get loginLoaderCheckingRole;

  /// No description provided for @loginLoaderVerifyAccess.
  ///
  /// In en, this message translates to:
  /// **'Please wait, verifying your access'**
  String get loginLoaderVerifyAccess;

  /// No description provided for @loginLoaderUnvarifiedRole.
  ///
  /// In en, this message translates to:
  /// **'Unable to verify user role'**
  String get loginLoaderUnvarifiedRole;

  /// No description provided for @attendanceHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance History'**
  String get attendanceHistoryTitle;

  /// No description provided for @attendanceHistoryCheckInCheckOutMessage.
  ///
  /// In en, this message translates to:
  /// **'All your past check-ins & check-outs'**
  String get attendanceHistoryCheckInCheckOutMessage;

  /// No description provided for @attendanceHistoryFailedLoadSummary.
  ///
  /// In en, this message translates to:
  /// **'Failed to load summary'**
  String get attendanceHistoryFailedLoadSummary;

  /// No description provided for @attendanceHistoryNoAttendanceFound.
  ///
  /// In en, this message translates to:
  /// **'No attendance found'**
  String get attendanceHistoryNoAttendanceFound;

  /// No description provided for @attendanceHistoryAddAttendanceMessage.
  ///
  /// In en, this message translates to:
  /// **'Attendance will appear here once added'**
  String get attendanceHistoryAddAttendanceMessage;

  /// No description provided for @attendanceHistoryTotalWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'Total Working Days'**
  String get attendanceHistoryTotalWorkingDays;

  /// No description provided for @attendanceHistoryTotalAbsentDays.
  ///
  /// In en, this message translates to:
  /// **'Total Absent Days'**
  String get attendanceHistoryTotalAbsentDays;

  /// No description provided for @attendanceHistoryTotalHalfDays.
  ///
  /// In en, this message translates to:
  /// **'Total Half Days'**
  String get attendanceHistoryTotalHalfDays;

  /// No description provided for @attendanceHistoryAverageHoursPerDay.
  ///
  /// In en, this message translates to:
  /// **'Average Hours/Day'**
  String get attendanceHistoryAverageHoursPerDay;

  /// No description provided for @attendanceHistoryGenerateReport.
  ///
  /// In en, this message translates to:
  /// **'Generate Report'**
  String get attendanceHistoryGenerateReport;

  /// No description provided for @dailyAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Attendance'**
  String get dailyAttendanceTitle;

  /// No description provided for @dailyAttendanceGpsTracking.
  ///
  /// In en, this message translates to:
  /// **'GPS Active - Auto location will be captured'**
  String get dailyAttendanceGpsTracking;

  /// No description provided for @dailyAttendanceEnableGps.
  ///
  /// In en, this message translates to:
  /// **'Please enable GPS to continue'**
  String get dailyAttendanceEnableGps;

  /// No description provided for @dailyAttendanceLastCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Your last checked out location'**
  String get dailyAttendanceLastCheckOut;

  /// No description provided for @dailyAttendanceLastCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Your last checked in location'**
  String get dailyAttendanceLastCheckIn;

  /// No description provided for @dailyAttendanceErrorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading attendance data'**
  String get dailyAttendanceErrorLoadingData;

  /// No description provided for @dailyAttendanceCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check In'**
  String get dailyAttendanceCheckIn;

  /// No description provided for @dailyAttendanceCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Check Out'**
  String get dailyAttendanceCheckOut;

  /// No description provided for @dailyAttendacneNotCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Not Checked In'**
  String get dailyAttendacneNotCheckedIn;

  /// No description provided for @dailyAttendanceNotCheckedInToday.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t checked in for the day yet.'**
  String get dailyAttendanceNotCheckedInToday;

  /// No description provided for @dailyAttendanceRecentAttendance.
  ///
  /// In en, this message translates to:
  /// **'Recent Attendance'**
  String get dailyAttendanceRecentAttendance;

  /// No description provided for @dailyAttendanceViewFullHistory.
  ///
  /// In en, this message translates to:
  /// **'View Full History'**
  String get dailyAttendanceViewFullHistory;

  /// No description provided for @greetingsGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingsGoodMorning;

  /// No description provided for @greetingsGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingsGoodAfternoon;

  /// No description provided for @greetingsEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingsEvening;

  /// No description provided for @srDashboardDataLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to load data'**
  String get srDashboardDataLoadFailed;

  /// No description provided for @srDashboardRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get srDashboardRetry;

  /// No description provided for @srDashboardFailedToLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile information.'**
  String get srDashboardFailedToLoadProfile;

  /// No description provided for @srDashboardProductiveDay.
  ///
  /// In en, this message translates to:
  /// **'Have a productive day!'**
  String get srDashboardProductiveDay;

  /// No description provided for @srDashboardTodaySales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sales'**
  String get srDashboardTodaySales;

  /// No description provided for @srDashboardWeeklyTarget.
  ///
  /// In en, this message translates to:
  /// **'Weekly Target'**
  String get srDashboardWeeklyTarget;

  /// No description provided for @srDashboardMonthlyTarget.
  ///
  /// In en, this message translates to:
  /// **'Monthly Target'**
  String get srDashboardMonthlyTarget;

  /// No description provided for @srDashboardAchieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get srDashboardAchieved;

  /// No description provided for @srDashboardTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get srDashboardTarget;

  /// No description provided for @srDashboardWeeklySales.
  ///
  /// In en, this message translates to:
  /// **'Weekly Sales'**
  String get srDashboardWeeklySales;

  /// No description provided for @srDashboardTodaysVisitPlan.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Visit Plan'**
  String get srDashboardTodaysVisitPlan;

  /// No description provided for @srDashboardOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get srDashboardOrder;

  /// No description provided for @srDashboardSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get srDashboardSecondary;

  /// No description provided for @srDashboardPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get srDashboardPartner;

  /// No description provided for @srDashboardCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get srDashboardCollection;

  /// No description provided for @srDashboardAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get srDashboardAttendance;

  /// No description provided for @srDashboardDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get srDashboardDelivery;

  /// No description provided for @srDashboardStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get srDashboardStock;

  /// No description provided for @srDashboardVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get srDashboardVisit;

  /// No description provided for @srDashboardDamage.
  ///
  /// In en, this message translates to:
  /// **'Damage'**
  String get srDashboardDamage;

  /// No description provided for @dealerManageStoreAndRewards.
  ///
  /// In en, this message translates to:
  /// **'Manage your store & rewards easily'**
  String get dealerManageStoreAndRewards;

  /// No description provided for @dealerProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get dealerProfile;

  /// No description provided for @dealerFailedToLoadProfileInformation.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile information.'**
  String get dealerFailedToLoadProfileInformation;

  /// No description provided for @dealerUpdatedToday.
  ///
  /// In en, this message translates to:
  /// **'Updated today'**
  String get dealerUpdatedToday;

  /// No description provided for @dealerInventoryValue.
  ///
  /// In en, this message translates to:
  /// **'Inventory Value'**
  String get dealerInventoryValue;

  /// No description provided for @dealerTapToViewRewards.
  ///
  /// In en, this message translates to:
  /// **'Tap to view rewards'**
  String get dealerTapToViewRewards;

  /// No description provided for @dealerYourPoints.
  ///
  /// In en, this message translates to:
  /// **'Your Points'**
  String get dealerYourPoints;

  /// No description provided for @dealerPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get dealerPoints;

  /// No description provided for @dealerCurrentInventory.
  ///
  /// In en, this message translates to:
  /// **'Current Inventory'**
  String get dealerCurrentInventory;

  /// No description provided for @dealerViewAllInventory.
  ///
  /// In en, this message translates to:
  /// **'View All Inventory'**
  String get dealerViewAllInventory;

  /// No description provided for @dealerLowStockAlerts.
  ///
  /// In en, this message translates to:
  /// **'Low Stock Alerts'**
  String get dealerLowStockAlerts;

  /// No description provided for @dealerSeeAllAlerts.
  ///
  /// In en, this message translates to:
  /// **'See All Alerts'**
  String get dealerSeeAllAlerts;

  /// No description provided for @dealerCallSrNow.
  ///
  /// In en, this message translates to:
  /// **'Call SR Now'**
  String get dealerCallSrNow;

  /// No description provided for @dealerStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get dealerStockLabel;

  /// No description provided for @dealerAllStock.
  ///
  /// In en, this message translates to:
  /// **'All Stock'**
  String get dealerAllStock;

  /// No description provided for @dealerScanReward.
  ///
  /// In en, this message translates to:
  /// **'Scan Reward'**
  String get dealerScanReward;

  /// No description provided for @dealerLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get dealerLowStock;

  /// No description provided for @earnRewardsOnEveryScan.
  ///
  /// In en, this message translates to:
  /// **'Earn rewards on every scan'**
  String get earnRewardsOnEveryScan;

  /// No description provided for @scanQrToEarnPoints.
  ///
  /// In en, this message translates to:
  /// **'Scan product QR codes to earn points and redeem exciting prizes.'**
  String get scanQrToEarnPoints;

  /// No description provided for @scanNow.
  ///
  /// In en, this message translates to:
  /// **'Scan Now'**
  String get scanNow;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @unknownShop.
  ///
  /// In en, this message translates to:
  /// **'Unknown Shop'**
  String get unknownShop;

  /// No description provided for @addressNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Address not available'**
  String get addressNotAvailable;

  /// No description provided for @failedToLoadVisitPlans.
  ///
  /// In en, this message translates to:
  /// **'Failed to load visit plans'**
  String get failedToLoadVisitPlans;

  /// No description provided for @noVisitPlansForToday.
  ///
  /// In en, this message translates to:
  /// **'No visit plans for today'**
  String get noVisitPlansForToday;

  /// No description provided for @enjoyAFreeDayOr.
  ///
  /// In en, this message translates to:
  /// **'Enjoy a free day or '**
  String get enjoyAFreeDayOr;

  /// No description provided for @createNewVisitPlan.
  ///
  /// In en, this message translates to:
  /// **'create a new visit plan'**
  String get createNewVisitPlan;

  /// No description provided for @collectionEntry.
  ///
  /// In en, this message translates to:
  /// **'Collection Entry'**
  String get collectionEntry;

  /// No description provided for @invoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoices;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'SELECTED'**
  String get selected;

  /// No description provided for @outstanding.
  ///
  /// In en, this message translates to:
  /// **'Outstanding'**
  String get outstanding;

  /// No description provided for @outstandingCapital.
  ///
  /// In en, this message translates to:
  /// **'OUTSTANDING'**
  String get outstandingCapital;

  /// No description provided for @totalDue.
  ///
  /// In en, this message translates to:
  /// **'TOTAL DUE'**
  String get totalDue;

  /// No description provided for @amountReceived.
  ///
  /// In en, this message translates to:
  /// **'AMOUNT RECEIVED'**
  String get amountReceived;

  /// No description provided for @scrollToSeeMore.
  ///
  /// In en, this message translates to:
  /// **'Scroll to see more'**
  String get scrollToSeeMore;

  /// No description provided for @remainingDue.
  ///
  /// In en, this message translates to:
  /// **'Remaining Due'**
  String get remainingDue;

  /// No description provided for @remarksOptional.
  ///
  /// In en, this message translates to:
  /// **'Remarks (Optional)'**
  String get remarksOptional;

  /// No description provided for @confirmCollection.
  ///
  /// In en, this message translates to:
  /// **'Confirm Collection'**
  String get confirmCollection;

  /// No description provided for @collections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collections;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// No description provided for @noInvoicesFound.
  ///
  /// In en, this message translates to:
  /// **'No Invoices found'**
  String get noInvoicesFound;

  /// No description provided for @invoicesWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Invoices will appear here once added'**
  String get invoicesWillAppearOnceAdded;

  /// No description provided for @totalCollections.
  ///
  /// In en, this message translates to:
  /// **'Total Collections'**
  String get totalCollections;

  /// No description provided for @totalOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Total Outstanding'**
  String get totalOutstanding;

  /// No description provided for @lastPayment.
  ///
  /// In en, this message translates to:
  /// **'LAST PAYMENT'**
  String get lastPayment;

  /// No description provided for @partnerSelection.
  ///
  /// In en, this message translates to:
  /// **'Partner Selection'**
  String get partnerSelection;

  /// No description provided for @noPartnersFound.
  ///
  /// In en, this message translates to:
  /// **'No partners found'**
  String get noPartnersFound;

  /// No description provided for @partnersWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Partners will appear here once added'**
  String get partnersWillAppearOnceAdded;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @collectionRecorded.
  ///
  /// In en, this message translates to:
  /// **'Collection Recorded'**
  String get collectionRecorded;

  /// No description provided for @successfully.
  ///
  /// In en, this message translates to:
  /// **'Successfully'**
  String get successfully;

  /// No description provided for @totalAmountCollected.
  ///
  /// In en, this message translates to:
  /// **'Total Amount Collected'**
  String get totalAmountCollected;

  /// No description provided for @addNewCollection.
  ///
  /// In en, this message translates to:
  /// **'Add New Collection'**
  String get addNewCollection;

  /// No description provided for @outstandingInvoices.
  ///
  /// In en, this message translates to:
  /// **'Outstanding Invoices'**
  String get outstandingInvoices;

  /// No description provided for @unknownAddress.
  ///
  /// In en, this message translates to:
  /// **'Unknown Address'**
  String get unknownAddress;

  /// No description provided for @selectedDueAmount.
  ///
  /// In en, this message translates to:
  /// **'Selected Due Amount'**
  String get selectedDueAmount;

  /// No description provided for @unknownReference.
  ///
  /// In en, this message translates to:
  /// **'Unknown Reference'**
  String get unknownReference;

  /// No description provided for @orderId.
  ///
  /// In en, this message translates to:
  /// **'Order ID'**
  String get orderId;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @invoiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Invoice Total'**
  String get invoiceTotal;

  /// No description provided for @dueAmount.
  ///
  /// In en, this message translates to:
  /// **'Due Amount'**
  String get dueAmount;

  /// No description provided for @proceedToCollection.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Collection'**
  String get proceedToCollection;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @deliveredItems.
  ///
  /// In en, this message translates to:
  /// **'Delivered Items'**
  String get deliveredItems;

  /// No description provided for @deliveredCapital.
  ///
  /// In en, this message translates to:
  /// **'DELIVERED'**
  String get deliveredCapital;

  /// No description provided for @returnableCapital.
  ///
  /// In en, this message translates to:
  /// **'RETURNABLE'**
  String get returnableCapital;

  /// No description provided for @partnerInformation.
  ///
  /// In en, this message translates to:
  /// **'Partner Information'**
  String get partnerInformation;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'CUSTOMER'**
  String get customer;

  /// No description provided for @shippingAddress.
  ///
  /// In en, this message translates to:
  /// **'SHIPPING ADDRESS'**
  String get shippingAddress;

  /// No description provided for @submitReturn.
  ///
  /// In en, this message translates to:
  /// **'Submit Return'**
  String get submitReturn;

  /// No description provided for @deliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get deliveries;

  /// No description provided for @noDeliveriesFound.
  ///
  /// In en, this message translates to:
  /// **'No deliveries found'**
  String get noDeliveriesFound;

  /// No description provided for @deliveriesWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Deliveries will appear here once added'**
  String get deliveriesWillAppearOnceAdded;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @returns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get returns;

  /// No description provided for @manageFieldReplacementsAndStockReturns.
  ///
  /// In en, this message translates to:
  /// **'Manage field replacements and stock returns'**
  String get manageFieldReplacementsAndStockReturns;

  /// No description provided for @failedToLoadReturnSummary.
  ///
  /// In en, this message translates to:
  /// **'Failed to load return summary.'**
  String get failedToLoadReturnSummary;

  /// No description provided for @initiateNewReturn.
  ///
  /// In en, this message translates to:
  /// **'Initiate New Return'**
  String get initiateNewReturn;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @failedToLoadReturnActivities.
  ///
  /// In en, this message translates to:
  /// **'Failed to load return activities.'**
  String get failedToLoadReturnActivities;

  /// No description provided for @newRequests.
  ///
  /// In en, this message translates to:
  /// **'New Requests'**
  String get newRequests;

  /// No description provided for @pendingAdmin.
  ///
  /// In en, this message translates to:
  /// **'Pending Admin'**
  String get pendingAdmin;

  /// No description provided for @waitingPartners.
  ///
  /// In en, this message translates to:
  /// **'Waiting Partners'**
  String get waitingPartners;

  /// No description provided for @completedToday.
  ///
  /// In en, this message translates to:
  /// **'Completed Today'**
  String get completedToday;

  /// No description provided for @deliveryNo.
  ///
  /// In en, this message translates to:
  /// **'DELIVERY NO'**
  String get deliveryNo;

  /// No description provided for @requestedForReturn.
  ///
  /// In en, this message translates to:
  /// **'requested for return'**
  String get requestedForReturn;

  /// No description provided for @noReturnsFound.
  ///
  /// In en, this message translates to:
  /// **'No Returns found'**
  String get noReturnsFound;

  /// No description provided for @returnsWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Returns will appear here once added'**
  String get returnsWillAppearOnceAdded;

  /// No description provided for @deliveryOrderList.
  ///
  /// In en, this message translates to:
  /// **'Delivery Order List'**
  String get deliveryOrderList;

  /// No description provided for @partner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get partner;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @deliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date'**
  String get deliveryDate;

  /// No description provided for @deliverNow.
  ///
  /// In en, this message translates to:
  /// **'Deliver Now'**
  String get deliverNow;

  /// No description provided for @seeDetails.
  ///
  /// In en, this message translates to:
  /// **'See Details'**
  String get seeDetails;

  /// No description provided for @deliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Delivery Status'**
  String get deliveryStatus;

  /// No description provided for @deliveryCompleted.
  ///
  /// In en, this message translates to:
  /// **'Delivery Completed'**
  String get deliveryCompleted;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopName;

  /// No description provided for @deliveryType.
  ///
  /// In en, this message translates to:
  /// **'Delivery Type'**
  String get deliveryType;

  /// No description provided for @deliveryTime.
  ///
  /// In en, this message translates to:
  /// **'Delivery Time'**
  String get deliveryTime;

  /// No description provided for @deliveryItems.
  ///
  /// In en, this message translates to:
  /// **'Delivery Items'**
  String get deliveryItems;

  /// No description provided for @backToOrders.
  ///
  /// In en, this message translates to:
  /// **'Back to Orders'**
  String get backToOrders;

  /// No description provided for @photoEvidence.
  ///
  /// In en, this message translates to:
  /// **'Photo Evidence'**
  String get photoEvidence;

  /// No description provided for @deliveryLocation.
  ///
  /// In en, this message translates to:
  /// **'Delivery Location'**
  String get deliveryLocation;

  /// No description provided for @locationNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Location not configured'**
  String get locationNotConfigured;

  /// No description provided for @pleaseSetLocationToSeeDeliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Please set the location to see delivery address'**
  String get pleaseSetLocationToSeeDeliveryAddress;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @orderedQty.
  ///
  /// In en, this message translates to:
  /// **'Ordered Qty'**
  String get orderedQty;

  /// No description provided for @deliveredQty.
  ///
  /// In en, this message translates to:
  /// **'Delivered Qty'**
  String get deliveredQty;

  /// No description provided for @proceedToPOD.
  ///
  /// In en, this message translates to:
  /// **'Proceed to POD'**
  String get proceedToPOD;

  /// No description provided for @cartOverview.
  ///
  /// In en, this message translates to:
  /// **'Cart Overview'**
  String get cartOverview;

  /// No description provided for @reviewOrder.
  ///
  /// In en, this message translates to:
  /// **'Review Order'**
  String get reviewOrder;

  /// No description provided for @yourCartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty\''**
  String get yourCartIsEmpty;

  /// No description provided for @addProductsToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Add products to get started'**
  String get addProductsToGetStarted;

  /// No description provided for @confirmOrder.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order'**
  String get confirmOrder;

  /// No description provided for @totals.
  ///
  /// In en, this message translates to:
  /// **'TOTALS'**
  String get totals;

  /// No description provided for @paymentType.
  ///
  /// In en, this message translates to:
  /// **'PAYMENT TYPE'**
  String get paymentType;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @grandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand Total'**
  String get grandTotal;

  /// No description provided for @selectDeliveryDate.
  ///
  /// In en, this message translates to:
  /// **'Select Delivery Date'**
  String get selectDeliveryDate;

  /// No description provided for @deliveryAddress.
  ///
  /// In en, this message translates to:
  /// **'Delivery Address'**
  String get deliveryAddress;

  /// No description provided for @orderItemsCapital.
  ///
  /// In en, this message translates to:
  /// **'ORDER ITEMS'**
  String get orderItemsCapital;

  /// No description provided for @deliveryDetailsCapital.
  ///
  /// In en, this message translates to:
  /// **'DELIVERY DETAILS'**
  String get deliveryDetailsCapital;

  /// No description provided for @partnerDetails.
  ///
  /// In en, this message translates to:
  /// **'PARTNER DETAILS'**
  String get partnerDetails;

  /// No description provided for @dealerDetails.
  ///
  /// In en, this message translates to:
  /// **'DEALER DETAILS'**
  String get dealerDetails;

  /// No description provided for @retailerDetails.
  ///
  /// In en, this message translates to:
  /// **'RETAILER DETAILS'**
  String get retailerDetails;

  /// No description provided for @saleRecordedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Sale Recorded Successfully'**
  String get saleRecordedSuccessfully;

  /// No description provided for @startNewSale.
  ///
  /// In en, this message translates to:
  /// **'Start a New Sale'**
  String get startNewSale;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @productCatalog.
  ///
  /// In en, this message translates to:
  /// **'Product Catalog'**
  String get productCatalog;

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View Cart'**
  String get viewCart;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @packSize.
  ///
  /// In en, this message translates to:
  /// **'Pack Size'**
  String get packSize;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get noProductsFound;

  /// No description provided for @productsWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Products will appear here once added'**
  String get productsWillAppearOnceAdded;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @noOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No orders found'**
  String get noOrdersFound;

  /// No description provided for @ordersWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Orders will appear here once added'**
  String get ordersWillAppearOnceAdded;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @createSecondaryOrder.
  ///
  /// In en, this message translates to:
  /// **'Create Secondary Order'**
  String get createSecondaryOrder;

  /// No description provided for @selectDealer.
  ///
  /// In en, this message translates to:
  /// **'Select Dealer'**
  String get selectDealer;

  /// No description provided for @selectRetailer.
  ///
  /// In en, this message translates to:
  /// **'Select Retailer'**
  String get selectRetailer;

  /// No description provided for @createOrder.
  ///
  /// In en, this message translates to:
  /// **'Create Order'**
  String get createOrder;

  /// No description provided for @selectPartner.
  ///
  /// In en, this message translates to:
  /// **'Select Partner'**
  String get selectPartner;

  /// No description provided for @vat.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get vat;

  /// No description provided for @placeOrder.
  ///
  /// In en, this message translates to:
  /// **'PLACE ORDER'**
  String get placeOrder;

  /// No description provided for @addPartner.
  ///
  /// In en, this message translates to:
  /// **'Add Partner'**
  String get addPartner;

  /// No description provided for @createNewDealerOrRetailer.
  ///
  /// In en, this message translates to:
  /// **'Create new Dealer or Retailer'**
  String get createNewDealerOrRetailer;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @enterPartnersFullName.
  ///
  /// In en, this message translates to:
  /// **'Enter partner\'s full name'**
  String get enterPartnersFullName;

  /// No description provided for @ownerName.
  ///
  /// In en, this message translates to:
  /// **'Owner Name'**
  String get ownerName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @addressDetails.
  ///
  /// In en, this message translates to:
  /// **'Address Details'**
  String get addressDetails;

  /// No description provided for @shopAddress.
  ///
  /// In en, this message translates to:
  /// **'Shop Address'**
  String get shopAddress;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @failedToLoadData.
  ///
  /// In en, this message translates to:
  /// **'Failed to load Data'**
  String get failedToLoadData;

  /// No description provided for @areaZone.
  ///
  /// In en, this message translates to:
  /// **'Area/Zone'**
  String get areaZone;

  /// No description provided for @selectZone.
  ///
  /// In en, this message translates to:
  /// **'Select Zone'**
  String get selectZone;

  /// No description provided for @failedToLoadAreas.
  ///
  /// In en, this message translates to:
  /// **'Failed to load areas'**
  String get failedToLoadAreas;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use Current Location'**
  String get useCurrentLocation;

  /// No description provided for @businessInfo.
  ///
  /// In en, this message translates to:
  /// **'Business Info'**
  String get businessInfo;

  /// No description provided for @potential.
  ///
  /// In en, this message translates to:
  /// **'Business Info'**
  String get potential;

  /// No description provided for @shopPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Shop Photo (Optional)'**
  String get shopPhotoOptional;

  /// No description provided for @profileImage.
  ///
  /// In en, this message translates to:
  /// **'Profile Image'**
  String get profileImage;

  /// No description provided for @nidImage.
  ///
  /// In en, this message translates to:
  /// **'Nid Image'**
  String get nidImage;

  /// No description provided for @birthCertificateImage.
  ///
  /// In en, this message translates to:
  /// **'Birth Certificate Image'**
  String get birthCertificateImage;

  /// No description provided for @tradeLicense.
  ///
  /// In en, this message translates to:
  /// **'Trade License'**
  String get tradeLicense;

  /// No description provided for @tin.
  ///
  /// In en, this message translates to:
  /// **'TIN'**
  String get tin;

  /// No description provided for @savePartner.
  ///
  /// In en, this message translates to:
  /// **'Save Partner'**
  String get savePartner;

  /// No description provided for @selectDistrict.
  ///
  /// In en, this message translates to:
  /// **'Select District'**
  String get selectDistrict;

  /// No description provided for @currentInventory.
  ///
  /// In en, this message translates to:
  /// **'Current Inventory'**
  String get currentInventory;

  /// No description provided for @partners.
  ///
  /// In en, this message translates to:
  /// **'Partners'**
  String get partners;

  /// No description provided for @myWallet.
  ///
  /// In en, this message translates to:
  /// **'My Wallet'**
  String get myWallet;

  /// No description provided for @noTransferPlanFound.
  ///
  /// In en, this message translates to:
  /// **'No transfer plan found'**
  String get noTransferPlanFound;

  /// No description provided for @rewardTransferWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Reward transfer will appear here once added'**
  String get rewardTransferWillAppearOnceAdded;

  /// No description provided for @availableBalance.
  ///
  /// In en, this message translates to:
  /// **'AVAILABLE BALANCE'**
  String get availableBalance;

  /// No description provided for @conversionRate.
  ///
  /// In en, this message translates to:
  /// **'Conversion Rate: 1 Point = ৳1.00'**
  String get conversionRate;

  /// No description provided for @transferPoints.
  ///
  /// In en, this message translates to:
  /// **'Transfer Points'**
  String get transferPoints;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @transferPointsToLavishoPower.
  ///
  /// In en, this message translates to:
  /// **'Transfer Points to Lavisho Power'**
  String get transferPointsToLavishoPower;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @noName.
  ///
  /// In en, this message translates to:
  /// **'No Name'**
  String get noName;

  /// No description provided for @noEmail.
  ///
  /// In en, this message translates to:
  /// **'No Email'**
  String get noEmail;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @appPreferences.
  ///
  /// In en, this message translates to:
  /// **'APP PREFERENCES'**
  String get appPreferences;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @oldPassword.
  ///
  /// In en, this message translates to:
  /// **'Old Password'**
  String get oldPassword;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @createVisit.
  ///
  /// In en, this message translates to:
  /// **'Create Visit'**
  String get createVisit;

  /// No description provided for @partnerType.
  ///
  /// In en, this message translates to:
  /// **'Partner Type'**
  String get partnerType;

  /// No description provided for @selectType.
  ///
  /// In en, this message translates to:
  /// **'Select Type'**
  String get selectType;

  /// No description provided for @searchPartner.
  ///
  /// In en, this message translates to:
  /// **'Search Partner'**
  String get searchPartner;

  /// No description provided for @selectPartnerTypeFirst.
  ///
  /// In en, this message translates to:
  /// **'Select Partner Type first'**
  String get selectPartnerTypeFirst;

  /// No description provided for @visitDate.
  ///
  /// In en, this message translates to:
  /// **'Visit Date'**
  String get visitDate;

  /// No description provided for @expectedTime.
  ///
  /// In en, this message translates to:
  /// **'Expected Time'**
  String get expectedTime;

  /// No description provided for @visitPurpose.
  ///
  /// In en, this message translates to:
  /// **'Visit Purpose'**
  String get visitPurpose;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'(Optional)'**
  String get optional;

  /// No description provided for @saveVisitPlan.
  ///
  /// In en, this message translates to:
  /// **'Save Visit Plan'**
  String get saveVisitPlan;

  /// No description provided for @inVisit.
  ///
  /// In en, this message translates to:
  /// **'In-Visit'**
  String get inVisit;

  /// No description provided for @onSite.
  ///
  /// In en, this message translates to:
  /// **'On Site'**
  String get onSite;

  /// No description provided for @started.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get started;

  /// No description provided for @visitActions.
  ///
  /// In en, this message translates to:
  /// **'Visit Actions'**
  String get visitActions;

  /// No description provided for @visitNotes.
  ///
  /// In en, this message translates to:
  /// **'Visit Notes'**
  String get visitNotes;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get navigate;

  /// No description provided for @endVisit.
  ///
  /// In en, this message translates to:
  /// **'End Visit'**
  String get endVisit;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save Note'**
  String get saveNote;

  /// No description provided for @takeOrder.
  ///
  /// In en, this message translates to:
  /// **'Take Order'**
  String get takeOrder;

  /// No description provided for @collectPayment.
  ///
  /// In en, this message translates to:
  /// **'Collect Payment'**
  String get collectPayment;

  /// No description provided for @checkStock.
  ///
  /// In en, this message translates to:
  /// **'Check Stock'**
  String get checkStock;

  /// No description provided for @makeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Make Delivery'**
  String get makeDelivery;

  /// No description provided for @editNotes.
  ///
  /// In en, this message translates to:
  /// **'Edit Notes'**
  String get editNotes;

  /// No description provided for @addNotes.
  ///
  /// In en, this message translates to:
  /// **'Add Notes'**
  String get addNotes;

  /// No description provided for @photoCaptured.
  ///
  /// In en, this message translates to:
  /// **'Photo Captured'**
  String get photoCaptured;

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture Photo'**
  String get capturePhoto;

  /// No description provided for @visitPlan.
  ///
  /// In en, this message translates to:
  /// **'Visit Plan'**
  String get visitPlan;

  /// No description provided for @noVisitPlanFound.
  ///
  /// In en, this message translates to:
  /// **'No visit plan found'**
  String get noVisitPlanFound;

  /// No description provided for @visitPlanWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Visit plan will appear here once added'**
  String get visitPlanWillAppearOnceAdded;

  /// No description provided for @invalidDataProvider.
  ///
  /// In en, this message translates to:
  /// **'Invalid data provider'**
  String get invalidDataProvider;

  /// No description provided for @yourVisits.
  ///
  /// In en, this message translates to:
  /// **'Your visits'**
  String get yourVisits;

  /// No description provided for @failedToLoadSummary.
  ///
  /// In en, this message translates to:
  /// **'Failed to load summary'**
  String get failedToLoadSummary;

  /// No description provided for @plannedVisits.
  ///
  /// In en, this message translates to:
  /// **'Planned Visits'**
  String get plannedVisits;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @actionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Action Needed'**
  String get actionNeeded;

  /// No description provided for @missed.
  ///
  /// In en, this message translates to:
  /// **'MISSED'**
  String get missed;

  /// No description provided for @yourItinerary.
  ///
  /// In en, this message translates to:
  /// **'Your Itinerary'**
  String get yourItinerary;

  /// No description provided for @visitSummary.
  ///
  /// In en, this message translates to:
  /// **'Visit Summary'**
  String get visitSummary;

  /// No description provided for @partnerAddress.
  ///
  /// In en, this message translates to:
  /// **'Partner Address'**
  String get partnerAddress;

  /// No description provided for @notesRemarks.
  ///
  /// In en, this message translates to:
  /// **'NOTES & REMARKS'**
  String get notesRemarks;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'START'**
  String get start;

  /// No description provided for @end.
  ///
  /// In en, this message translates to:
  /// **'END'**
  String get end;

  /// No description provided for @visitPlans.
  ///
  /// In en, this message translates to:
  /// **'Visit Plans'**
  String get visitPlans;

  /// No description provided for @deliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'Delivery Details'**
  String get deliveryDetails;

  /// No description provided for @proofOfDelivery.
  ///
  /// In en, this message translates to:
  /// **'Proof of Delivery'**
  String get proofOfDelivery;

  /// No description provided for @deliveryPhotos.
  ///
  /// In en, this message translates to:
  /// **'DELIVERY PHOTOS'**
  String get deliveryPhotos;

  /// No description provided for @noImagesProvidedForEvidence.
  ///
  /// In en, this message translates to:
  /// **'No images provided for evidence'**
  String get noImagesProvidedForEvidence;

  /// No description provided for @orderItems.
  ///
  /// In en, this message translates to:
  /// **'Order Items'**
  String get orderItems;

  /// No description provided for @noItemsFoundForDelivery.
  ///
  /// In en, this message translates to:
  /// **'No items found for delivery'**
  String get noItemsFoundForDelivery;

  /// No description provided for @ord.
  ///
  /// In en, this message translates to:
  /// **'Ord: '**
  String get ord;

  /// No description provided for @del.
  ///
  /// In en, this message translates to:
  /// **'Del: '**
  String get del;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @deliveredBy.
  ///
  /// In en, this message translates to:
  /// **'Delivered By'**
  String get deliveredBy;

  /// No description provided for @totalItems.
  ///
  /// In en, this message translates to:
  /// **'Total Items'**
  String get totalItems;

  /// No description provided for @skus.
  ///
  /// In en, this message translates to:
  /// **'SKUs'**
  String get skus;

  /// No description provided for @totalQty.
  ///
  /// In en, this message translates to:
  /// **'Total Qty'**
  String get totalQty;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @paymentMethodLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load payment methods'**
  String get paymentMethodLoadFailed;

  /// No description provided for @selectPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Select payment method'**
  String get selectPaymentMethod;

  /// No description provided for @addAdditionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Add any additional notes...'**
  String get addAdditionalNotes;

  /// No description provided for @addInvoiceRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one invoice to register payment.'**
  String get addInvoiceRequired;

  /// No description provided for @selectPaymentMethodRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a payment method.'**
  String get selectPaymentMethodRequired;

  /// No description provided for @paymentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payment registered successfully.'**
  String get paymentSuccess;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter Amount'**
  String get enterAmount;

  /// No description provided for @dataRefreshMessage.
  ///
  /// In en, this message translates to:
  /// **'Data refreshed successfully'**
  String get dataRefreshMessage;

  /// No description provided for @otherImage.
  ///
  /// In en, this message translates to:
  /// **'Other Image'**
  String get otherImage;

  /// No description provided for @nid.
  ///
  /// In en, this message translates to:
  /// **'NID'**
  String get nid;

  /// No description provided for @additionalContactNumber.
  ///
  /// In en, this message translates to:
  /// **'Additional Contact Number'**
  String get additionalContactNumber;

  /// No description provided for @enterAppRole.
  ///
  /// In en, this message translates to:
  /// **'Please select role (Dealer/Retailer/Mechanic).'**
  String get enterAppRole;

  /// No description provided for @enterShopName.
  ///
  /// In en, this message translates to:
  /// **'Please enter shop / partner name.'**
  String get enterShopName;

  /// No description provided for @enterOwnerName.
  ///
  /// In en, this message translates to:
  /// **'Please enter owner name.'**
  String get enterOwnerName;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter email.'**
  String get enterEmail;

  /// No description provided for @enterAdditionalPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter additional contact.'**
  String get enterAdditionalPhone;

  /// No description provided for @enterNidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter nid number.'**
  String get enterNidNumber;

  /// No description provided for @enterNidImage.
  ///
  /// In en, this message translates to:
  /// **'Please upload nid image.'**
  String get enterNidImage;

  /// No description provided for @enterPhoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter mobile number.'**
  String get enterPhoneEmpty;

  /// No description provided for @enterPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid mobile number.'**
  String get enterPhoneInvalid;

  /// No description provided for @enterShopAddress.
  ///
  /// In en, this message translates to:
  /// **'Please enter shop address.'**
  String get enterShopAddress;

  /// No description provided for @enterDistrict.
  ///
  /// In en, this message translates to:
  /// **'Please select District.'**
  String get enterDistrict;

  /// No description provided for @enterArea.
  ///
  /// In en, this message translates to:
  /// **'Please select Area / Zone.'**
  String get enterArea;

  /// No description provided for @enterLocation.
  ///
  /// In en, this message translates to:
  /// **'Please set current location (Use Current Location).'**
  String get enterLocation;

  /// No description provided for @orderNow.
  ///
  /// In en, this message translates to:
  /// **'Order Now'**
  String get orderNow;

  /// No description provided for @visitPlanCaptureImage.
  ///
  /// In en, this message translates to:
  /// **'Please take a visit photo before ending the visit.'**
  String get visitPlanCaptureImage;

  /// No description provided for @reminderCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Selfie received — check-in complete.'**
  String get reminderCheckIn;

  /// No description provided for @setCustomPrice.
  ///
  /// In en, this message translates to:
  /// **'Set Custom Price'**
  String get setCustomPrice;

  /// No description provided for @savePrice.
  ///
  /// In en, this message translates to:
  /// **'Save Price'**
  String get savePrice;

  /// No description provided for @visitType.
  ///
  /// In en, this message translates to:
  /// **'Visit Type'**
  String get visitType;

  /// No description provided for @partnerVisit.
  ///
  /// In en, this message translates to:
  /// **'Partner Visit'**
  String get partnerVisit;

  /// No description provided for @areaVisit.
  ///
  /// In en, this message translates to:
  /// **'Area Visit'**
  String get areaVisit;

  /// No description provided for @areaInVisit.
  ///
  /// In en, this message translates to:
  /// **'Area Visit'**
  String get areaInVisit;

  /// No description provided for @exploration.
  ///
  /// In en, this message translates to:
  /// **'Exploration'**
  String get exploration;

  /// No description provided for @startedAt.
  ///
  /// In en, this message translates to:
  /// **'Started at'**
  String get startedAt;

  /// No description provided for @visitDuration.
  ///
  /// In en, this message translates to:
  /// **'VISIT DURATION'**
  String get visitDuration;

  /// No description provided for @addNewPartner.
  ///
  /// In en, this message translates to:
  /// **'Add New Partner'**
  String get addNewPartner;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check In'**
  String get checkIn;

  /// No description provided for @photoProof.
  ///
  /// In en, this message translates to:
  /// **'Photo Proof'**
  String get photoProof;

  /// No description provided for @tapToCapturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Tap to capture photo'**
  String get tapToCapturePhoto;

  /// No description provided for @shopVisible.
  ///
  /// In en, this message translates to:
  /// **'Ensure shop facade is visible'**
  String get shopVisible;

  /// No description provided for @addAnyObservations.
  ///
  /// In en, this message translates to:
  /// **'Add any initial observations or key points...'**
  String get addAnyObservations;

  /// No description provided for @submitCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Submit Check-In'**
  String get submitCheckIn;

  /// No description provided for @shopsVisited.
  ///
  /// In en, this message translates to:
  /// **'Shops Visited'**
  String get shopsVisited;

  /// No description provided for @achievement.
  ///
  /// In en, this message translates to:
  /// **'ACHIEVEMENT'**
  String get achievement;

  /// No description provided for @promotions.
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get promotions;

  /// No description provided for @promotionListHeader.
  ///
  /// In en, this message translates to:
  /// **'Promotions'**
  String get promotionListHeader;

  /// No description provided for @promotionWillAppearHereOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Promotions will appear here once added'**
  String get promotionWillAppearHereOnceAdded;

  /// No description provided for @noPromotionsFound.
  ///
  /// In en, this message translates to:
  /// **'No promotions found'**
  String get noPromotionsFound;

  /// No description provided for @offer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get offer;

  /// No description provided for @noPromotionDetails.
  ///
  /// In en, this message translates to:
  /// **'No promotion details available'**
  String get noPromotionDetails;

  /// No description provided for @promotionDetails.
  ///
  /// In en, this message translates to:
  /// **'Promotion Details'**
  String get promotionDetails;

  /// No description provided for @connectToServer.
  ///
  /// In en, this message translates to:
  /// **'Connect to Server'**
  String get connectToServer;

  /// No description provided for @setCompanyServer.
  ///
  /// In en, this message translates to:
  /// **'Set your company server address to continue'**
  String get setCompanyServer;

  /// No description provided for @serverUrl.
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrl;

  /// No description provided for @yourCompanyUrlHint.
  ///
  /// In en, this message translates to:
  /// **'https://yourcompany.com'**
  String get yourCompanyUrlHint;

  /// No description provided for @example.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get example;

  /// No description provided for @companyUrlExample.
  ///
  /// In en, this message translates to:
  /// **'https://dms.tirzok.com'**
  String get companyUrlExample;

  /// No description provided for @scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'SCAN QR CODE'**
  String get scanQrCode;

  /// No description provided for @connectedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Server connected successfully'**
  String get connectedSuccessfully;

  /// No description provided for @checkingConnection.
  ///
  /// In en, this message translates to:
  /// **'Verifying server connection...'**
  String get checkingConnection;

  /// No description provided for @connectionFailure.
  ///
  /// In en, this message translates to:
  /// **'Unable to connect to server. Please check the URL and try again'**
  String get connectionFailure;

  /// No description provided for @offlineDashboardMessage.
  ///
  /// In en, this message translates to:
  /// **'Offline: dashboard data is unavailable until you reconnect.'**
  String get offlineDashboardMessage;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get testConnection;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get saveAndContinue;

  /// No description provided for @connectionSecurityMessage.
  ///
  /// In en, this message translates to:
  /// **'Only use the server URL provided by your company admin. Unauthorized access is strictly prohibited.'**
  String get connectionSecurityMessage;

  /// No description provided for @dmsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'DMS APP VERSION'**
  String get dmsAppVersion;

  /// No description provided for @serverConfig.
  ///
  /// In en, this message translates to:
  /// **'Server Setup'**
  String get serverConfig;

  /// No description provided for @serverChange.
  ///
  /// In en, this message translates to:
  /// **'Change Server?'**
  String get serverChange;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Changing the server will log you out. You will need to sign in again to continue.'**
  String get logoutConfirmation;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @leaveIcon.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveIcon;

  /// No description provided for @expenseIcon.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expenseIcon;

  /// No description provided for @expenseHub.
  ///
  /// In en, this message translates to:
  /// **'ExpenseHub'**
  String get expenseHub;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @myExpenses.
  ///
  /// In en, this message translates to:
  /// **'My Expenses'**
  String get myExpenses;

  /// No description provided for @expenseDetails.
  ///
  /// In en, this message translates to:
  /// **'Expense Details'**
  String get expenseDetails;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get today;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'THIS MONTH'**
  String get thisMonth;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @recentExpenses.
  ///
  /// In en, this message translates to:
  /// **'Recent Expenses'**
  String get recentExpenses;

  /// No description provided for @noExpensesFound.
  ///
  /// In en, this message translates to:
  /// **'No expenses found'**
  String get noExpensesFound;

  /// No description provided for @expensesWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Expenses will appear here once added'**
  String get expensesWillAppearOnceAdded;

  /// No description provided for @unknownExpense.
  ///
  /// In en, this message translates to:
  /// **'Unknown Expense'**
  String get unknownExpense;

  /// No description provided for @unknownExpenseType.
  ///
  /// In en, this message translates to:
  /// **'Unknown Type'**
  String get unknownExpenseType;

  /// No description provided for @expenseType.
  ///
  /// In en, this message translates to:
  /// **'Expense Type'**
  String get expenseType;

  /// No description provided for @expenseAmount.
  ///
  /// In en, this message translates to:
  /// **'Expense Amount'**
  String get expenseAmount;

  /// No description provided for @expenseDate.
  ///
  /// In en, this message translates to:
  /// **'Expense Date'**
  String get expenseDate;

  /// No description provided for @expenseName.
  ///
  /// In en, this message translates to:
  /// **'Expense Name'**
  String get expenseName;

  /// No description provided for @expenseDescription.
  ///
  /// In en, this message translates to:
  /// **'Expense Description'**
  String get expenseDescription;

  /// No description provided for @expenseEvidence.
  ///
  /// In en, this message translates to:
  /// **'Expense Evidence'**
  String get expenseEvidence;

  /// No description provided for @addExpenseEvidence.
  ///
  /// In en, this message translates to:
  /// **'Add Expense Evidence'**
  String get addExpenseEvidence;

  /// No description provided for @selectExpenseType.
  ///
  /// In en, this message translates to:
  /// **'Select Expense Type'**
  String get selectExpenseType;

  /// No description provided for @expenseAdditionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Add any additional details here...'**
  String get expenseAdditionalNotes;

  /// No description provided for @submitExpense.
  ///
  /// In en, this message translates to:
  /// **'Submit Expense'**
  String get submitExpense;

  /// No description provided for @processingExpenseSubmission.
  ///
  /// In en, this message translates to:
  /// **'Processing Expense Submission...'**
  String get processingExpenseSubmission;

  /// No description provided for @completeAllHighlightedSection.
  ///
  /// In en, this message translates to:
  /// **'Please complete all mandatory sections highlighted in red.'**
  String get completeAllHighlightedSection;

  /// No description provided for @expenseAddedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Expense has been successfully created!'**
  String get expenseAddedSuccessfully;

  /// No description provided for @failedToCreateExpenseSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Failed to create expense! Please try again later!'**
  String get failedToCreateExpenseSuccessfully;

  /// No description provided for @rejectionReason.
  ///
  /// In en, this message translates to:
  /// **'Rejection Reason'**
  String get rejectionReason;

  /// No description provided for @information.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get information;

  /// No description provided for @dateOfExpense.
  ///
  /// In en, this message translates to:
  /// **'Date of Expense'**
  String get dateOfExpense;

  /// No description provided for @noteNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Note is not provided'**
  String get noteNotProvided;

  /// No description provided for @submitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get submitted;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @receiptPreview.
  ///
  /// In en, this message translates to:
  /// **'Receipt Preview'**
  String get receiptPreview;

  /// No description provided for @returnToExpenseHub.
  ///
  /// In en, this message translates to:
  /// **'Return To ExpenseHub'**
  String get returnToExpenseHub;

  /// No description provided for @leaveDashboard.
  ///
  /// In en, this message translates to:
  /// **'Leave Dashboard'**
  String get leaveDashboard;

  /// No description provided for @manageYourTimeOff.
  ///
  /// In en, this message translates to:
  /// **'Manage your time off and view balances.'**
  String get manageYourTimeOff;

  /// No description provided for @leaveBalances.
  ///
  /// In en, this message translates to:
  /// **'LEAVE BALANCES'**
  String get leaveBalances;

  /// No description provided for @casual.
  ///
  /// In en, this message translates to:
  /// **'CASUAL (CL)'**
  String get casual;

  /// No description provided for @sick.
  ///
  /// In en, this message translates to:
  /// **'SICK (SL)'**
  String get sick;

  /// No description provided for @earned.
  ///
  /// In en, this message translates to:
  /// **'EARNED (EL)'**
  String get earned;

  /// No description provided for @remainingDays.
  ///
  /// In en, this message translates to:
  /// **'REMAINING DAYS'**
  String get remainingDays;

  /// No description provided for @applyForLeave.
  ///
  /// In en, this message translates to:
  /// **'Apply for Leave'**
  String get applyForLeave;

  /// No description provided for @myLeaveRequests.
  ///
  /// In en, this message translates to:
  /// **'My Leave Requests'**
  String get myLeaveRequests;

  /// No description provided for @noLeaveRecordFound.
  ///
  /// In en, this message translates to:
  /// **'No leave record found'**
  String get noLeaveRecordFound;

  /// No description provided for @leaveWillAppearOnceAdded.
  ///
  /// In en, this message translates to:
  /// **'Leave will appear here once added'**
  String get leaveWillAppearOnceAdded;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'DURATION'**
  String get duration;

  /// No description provided for @dates.
  ///
  /// In en, this message translates to:
  /// **'DATES'**
  String get dates;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @appliedOn.
  ///
  /// In en, this message translates to:
  /// **'Applied on'**
  String get appliedOn;

  /// No description provided for @leaveDetails.
  ///
  /// In en, this message translates to:
  /// **'Leave Details'**
  String get leaveDetails;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'REASON'**
  String get reason;

  /// No description provided for @noDescriptionProvidedForLeave.
  ///
  /// In en, this message translates to:
  /// **'No reason was provided for this leave.'**
  String get noDescriptionProvidedForLeave;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel Request'**
  String get cancelRequest;

  /// No description provided for @requestCanBeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Requests can only be cancelled while in \'Pending\' status'**
  String get requestCanBeCancelled;

  /// No description provided for @requestJourney.
  ///
  /// In en, this message translates to:
  /// **'Request Journey'**
  String get requestJourney;

  /// No description provided for @requestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Request Submitted'**
  String get requestSubmitted;

  /// No description provided for @managerReview.
  ///
  /// In en, this message translates to:
  /// **'Manager Review'**
  String get managerReview;

  /// No description provided for @backToLeaveList.
  ///
  /// In en, this message translates to:
  /// **'Back to Leave List'**
  String get backToLeaveList;

  /// No description provided for @leaveName.
  ///
  /// In en, this message translates to:
  /// **'Leave Name'**
  String get leaveName;

  /// No description provided for @leaveType.
  ///
  /// In en, this message translates to:
  /// **'Leave Type'**
  String get leaveType;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// No description provided for @applyForHalfDay.
  ///
  /// In en, this message translates to:
  /// **'Apply for half-day'**
  String get applyForHalfDay;

  /// No description provided for @deducthalfDaysFromBalance.
  ///
  /// In en, this message translates to:
  /// **'Deduct 0.5 days from balance'**
  String get deducthalfDaysFromBalance;

  /// No description provided for @reasonForLeave.
  ///
  /// In en, this message translates to:
  /// **'Reason for Leave'**
  String get reasonForLeave;

  /// No description provided for @supportingDocuments.
  ///
  /// In en, this message translates to:
  /// **'Supporting Documents (Optional)'**
  String get supportingDocuments;

  /// No description provided for @clickToUploadOrDragAndDrop.
  ///
  /// In en, this message translates to:
  /// **'Click to upload or drag & drop'**
  String get clickToUploadOrDragAndDrop;

  /// No description provided for @fileTypes.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG, or PNG (max. 5MB)'**
  String get fileTypes;

  /// No description provided for @selectLeaveCategory.
  ///
  /// In en, this message translates to:
  /// **'Select leave category'**
  String get selectLeaveCategory;

  /// No description provided for @brieflyExplainYourAbsence.
  ///
  /// In en, this message translates to:
  /// **'Briefly explain your absence...'**
  String get brieflyExplainYourAbsence;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
  String get submitApplication;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn': return AppLocalizationsBn();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}

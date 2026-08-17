class Constants {
  static final int baseScreenWidth = 428;
  static final int baseScreenHeight = 926;
  static const int imageQuality = 70;
  static const double imageMaxHeight = 1024;
  static const double imageMaxWidth = 1024;

  // API
  static final String baseApiUrl = "https://app.tirzokdms.tplerp.com";
  static final String companyName = "Tirzok DMS";

  static final String loginEndPoint = "/api/login";
  static final String checkAuthEndPoint = "/api/check_auth";
  static final String logOutEndPoint = "/api/logout";
  static final String dashboardSummaryEndPoint = "/api/mobile/sale/summary";
  static final String districtEndPoint = "/api/mobile/districts";
  static final String areaEndPoint = "/api/mobile/postcodes";
  static final String distributorCreateEndPoint = "/api/mobile/distributor";
  static final String distributorList = "/api/mobile/distributors";
  static final String productCatalogEndPoint = "/api/mobile/categories";
  static final String productEndPoint = "/api/mobile/products";
  static final String latestAttendanceEndPoint =
      "/api/mobile/attendance/latest";
  static final String attendanceCheckInOutEndPoint =
      "/api/mobile/attendance/check";
  static final String attenanceListEndPoint = "/api/mobile/attendance";
  static final String attendanceSummaryEndPoint =
      "/api/mobile/attendance/month/summary";
  static final String createOrderEndPoint = "/api/mobile/sale/order";
  static final String deliveryListEndPoint = "/api/mobile/delivery/list";
  static final String deliveryValidateEndPoint =
      "/api/mobile/delivery/validate";
  static final String returnSummaryEndPoint =
      "/api/mobile/return/delivery/summary";

  static final String returnCreateEndPoint = "/api/mobile/returns/request";

  static final String invoiceListEndPoint = "/api/mobile/invoice/list";
  static final String registerPaymentEndPoint =
      "/api/mobile/invoice/register/payment";
  static final String paymentJournalEndPoint = "/api/mobile/payment/journals";

  static final String dealerDashBoardSummaryEndPoint =
      "/api/mobile/stock/list/own";

  static final String srStockListEndPoint = "/api/mobile/stock/list/all";

  static final String mobileQrScannerEndPoint = "/api/mobile/qrcode/scan";

  static final String rewardPointListEndPoint =
      "/api/mobile/distributor/points";

  static final String saleOrderListEndPoint = "/api/mobile/sale/orders";

  static final String vistPlanListEndPoint = "/api/mobile/visit/plan/list";

  static final String visitPlanPurposeEndPoint = "/api/mobile/visit/purposes";

  static final String vistCreateEndPoint = "/api/mobile/visit/plan/add";

  static final String vistStartEndPoint = "/api/mobile/visit/plan/start";
  static final String vistEndEndPoint = "/api/mobile/visit/plan/end";
  static final String visitCheckInEndPoint = "/api/mobile/visit/plan/checkin";
  static final String pointsTransferHistoryEndPoint =
      "/api/mobile/distributor/points/transfer/history";

  static final String trackLocationEndPoint = "/api/mobile/sr/location";
  static final String rewardTransferEndPoint =
      "/api/mobile/distributor/points/transfer";

  static final String fetchProfileEndPoint = "/api/mobile/profile";
  static final String changePasswordEndPoint = "/api/mobile/change/password";
  static final String updateProfileEndPoint = "/api/mobile/profile";

  static final String saleOrderPdfEndPoint = "/api/mobile/sale/order/pdf";
  static final String promotionListEndPoint = "/api/mobile/promotions";

  static final String serverConnectionCheckEndPoint =
      "/api/mobile/company/info";

  static final String expenseSummaryEndPoint = "/api/mobile/expense/summary";
  static final String getExpenseListEndPoint = "/api/mobile/expenses";
  static final String getExpenseTypesEndPoint = "/api/mobile/expense/types";
  static final String createExpenseEndPoint = "/api/mobile/expense/create";

  static final String leaveTypeEndPoint = "/api/mobile/leave/types";
  static final String getLeaveListEndPoint = "/api/mobile/leaves";
  static final String leaveCreateEndPoint = "/api/mobile/leave/request";
  static final String leaveDeleteEndPoint = "/api/mobile/leave/delete";

  // local storage key
  static final String storageLanguagePrefKey = "app_language";
  static final String storageAuthPrefKey = "auth_info";
  static final String storageServerPrefKey = "server_info";

  static final String ddMmmmYyyyDateFormat = "dd MMM yyyy, EEEE";
  static final String mmmmYyyyDateFormat = "MMMM yyyy";
  static final String ddMMYYYYTimeDateFormat = "dd MMM yyyy, hh:mm a";
  static final String ddMMYYTimeDateFormat = "dd MMM yy, hh:mm a";
  static final String mmMDdYYYYTimeDateFormat = "MMM dd, yyyy • hh:mm a";
  static final String ddMMYYTimeFormat = "dd MMM yy";
  static final String ddMMYYYYDateFormat = "dd MMM yyyy";
  static final String yyyyMmDdDateFormat = "yyyy-MM-dd";
  static final String ddMmYyDateFormat = "dd-MM-yy";
  static final String hhMMDateFormat = "hh:mm a";
  static final String ddMMMYYYYSpaceDateFormat = "dd MMM, yy";
  static final String mmMDdYySpaceDateFormat = "MMM dd, yy";
  static final String mmMDdYyyySpaceDateFormat = "MMM dd, yyyy";
  static final String mmmmDdYyyyDateFormat = "MMMM dd, yyyy";
  static final String mmmDdDateFormat = "MMM dd";
  static final String mmDdYyyyDateFormat = "MM/dd/yyyy";
  // assets link
  static final String boxSvg = "lib/assets/svgs/box.svg";
  static final String bangladeshImage = "lib/assets/images/bangladesh-flag.png";
  static final String wwwIconSvg = "lib/assets/svgs/www-icon.svg";
  static final String deleteIconSvg = "lib/assets/svgs/delete.svg";
  static final String loginLogoIcon = "lib/assets/images/bd.png";
  static final String mapPlaceholderImage =
      "lib/assets/images/map-placeholder.png";
  static final String loadingSandClock =
      "lib/assets/animations/loading-sand-clock.json";
  static final String takaSvg = "lib/assets/svgs/taka_bengali_letter.svg";
  static final String refreshIconSvg = "lib/assets/svgs/refresh-icon.svg";
  static final String mapLoader = "lib/assets/animations/map-pin-location.json";
  static final String apiLoaderAnimation =
      "lib/assets/animations/loading-paperplane.json";
  static final String errorLoadingDataAnimation =
      "lib/assets/animations/error.json";

  static final String dashBoardOrderIcon = "lib/assets/images/order.png";
  static final String dashBoardSecondaryOrderIcon =
      "lib/assets/images/secondary.png";
  static final String dashBoardPartnerIcon = "lib/assets/images/partner.png";
  static final String dashBoardCollectionIcon =
      "lib/assets/images/collection.png";
  static final String dashBoardAttendanceIcon =
      "lib/assets/images/attendance.png";
  static final String dashBoardDeliveryIcon = "lib/assets/images/delivery.png";
  static final String dashBoardStockIcon = "lib/assets/images/stock.png";
  static final String dashBoardReportIcon = "lib/assets/images/report.png";
  static final String dashBoardDamageIcon = "lib/assets/images/damage.png";
  static final String dashBoardVisitIcon = "lib/assets/images/visit.png";
  static final String dashBoardPromotionIcon =
      "lib/assets/images/promotions-icon.jpg";
  static final String companyImageIcon = "lib/assets/images/dms-icon.png";
  static final String leaveImageIcon = "lib/assets/images/leave.png";
  static final String expenseImageIcon = "lib/assets/images/expense.png";
}

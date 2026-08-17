import 'package:dms_app/l10n/app_localizations.dart';

String getLocalizedGreeting(AppLocalizations appText) {
  final hour = DateTime.now().hour;

  // 5:00 AM to 11:59 AM
  if (hour >= 5 && hour < 12) {
    return appText.greetingsGoodMorning;
  }

  // 12:00 PM to 4:59 PM
  if (hour >= 12 && hour < 17) {
    return appText.greetingsGoodAfternoon;
  }

  // 5:00 PM to 4:59 AM (Evening/Night)
  return appText.greetingsEvening;
}

String addressFormatter(String? address) {
  if (address == null) {
    return 'N/A';
  }
  return address.replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}

String doubleToAmPm(double time) {
  int hours = time.floor();
  int minutes = ((time - hours) * 60).round();

  String period = hours >= 12 ? "PM" : "AM";
  int displayHour = hours % 12;
  if (displayHour == 0) displayHour = 12;

  return "$displayHour:${minutes.toString().padLeft(2, '0')} $period";
}

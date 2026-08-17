import 'package:url_launcher/url_launcher.dart';

void openDialer(String phone) {
  if (!phone.startsWith('+880') && phone.length == 10) {
    phone = '+880$phone';
  }

  final uri = Uri(scheme: 'tel', path: phone);
  launchUrl(uri);
}

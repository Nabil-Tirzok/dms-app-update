import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiKeys {
  static String get mapsApiKey => dotenv.env['MAPS_API_KEY'] ?? '';

  static void validate() {
    assert(mapsApiKey.isNotEmpty, '''
      ❌ MAPS_API_KEY missing in .env file!
      Create `.env` in project root with:
      MAPS_API_KEY=your_actual_key_here
      ''');
  }
}

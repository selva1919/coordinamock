import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'services/festival_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    CoordinaApp(
      storage: FestivalStorageService(prefs),
      showSplash: true,
      requireLogin: true,
    ),
  );
}

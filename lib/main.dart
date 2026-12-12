import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'services/progress_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  final progressService = ProgressService(storage);
  runApp(BrainTwistApp(progressService: progressService));
}

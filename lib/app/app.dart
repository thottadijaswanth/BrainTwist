import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../features/home/home_screen.dart';
import '../models/player_progress.dart';
import '../services/progress_service.dart';
import 'theme/app_theme.dart';

class BrainTwistApp extends StatefulWidget {
  const BrainTwistApp({super.key, required this.progressService});

  final ProgressService progressService;

  @override
  State<BrainTwistApp> createState() => _BrainTwistAppState();
}

class _BrainTwistAppState extends State<BrainTwistApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.progressService.refreshDateBoundState();
    }
  }

  ThemeMode _resolveThemeMode(AppThemePreference pref) {
    switch (pref) {
      case AppThemePreference.system:
        return ThemeMode.system;
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.progressService,
      builder: (context, _) {
        final pref = widget.progressService.progress.themePreference;
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _resolveThemeMode(pref),
          home: HomeScreen(progressService: widget.progressService),
        );
      },
    );
  }
}

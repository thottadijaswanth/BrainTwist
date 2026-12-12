import 'package:material_ui/material_ui.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/constants/app_constants.dart';
import '../../models/player_progress.dart';
import '../../services/progress_service.dart';
import '../common/editorial_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.progressService});

  final ProgressService progressService;

  Future<void> _confirmReset(BuildContext context) async {
    final p = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset All Progress?'),
        content: const Text(
          'This will permanently erase your level progression, category mastery, daily streaks, statistics, and unlocked achievements. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: p.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset Progress'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await progressService.resetProgress();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('All progress has been reset.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: progressService,
          builder: (context, _) {
            final progress = progressService.progress;
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: [
                Text(
                  'PREFERENCES',
                  style: BrainTypography.sectionEyebrow(p.accent),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Sound Effects'),
                  subtitle: const Text('Subtle system click feedback on actions'),
                  value: progress.soundEnabled,
                  onChanged: (v) => progressService.setSoundEnabled(v),
                ),
                const HairlineDivider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Haptic Feedback'),
                  subtitle: const Text('Tactile response on submissions and hints'),
                  value: progress.hapticsEnabled,
                  onChanged: (v) => progressService.setHapticsEnabled(v),
                ),
                const HairlineDivider(),
                const SizedBox(height: 16),
                Text(
                  'APPEARANCE',
                  style: BrainTypography.sectionEyebrow(p.accent),
                ),
                const SizedBox(height: 12),
                RadioGroup<AppThemePreference>(
                  groupValue: progress.themePreference,
                  onChanged: (val) {
                    if (val != null) {
                      progressService.setThemePreference(val);
                    }
                  },
                  child: Column(
                    children: [
                      for (final option in AppThemePreference.values)
                        RadioListTile<AppThemePreference>(
                          contentPadding: EdgeInsets.zero,
                          value: option,
                          activeColor: p.accent,
                          title: Text(option.displayName),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const HairlineDivider(),
                const SizedBox(height: 22),

                Text(
                  'DATA',
                  style: BrainTypography.sectionEyebrow(p.accent),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_outline, color: p.error),
                  title: Text(
                    'Reset Progress',
                    style: TextStyle(
                      color: p.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: const Text(
                    'Permanently clear levels, streaks, stats, and achievements',
                  ),
                  onTap: () => _confirmReset(context),
                ),

                const SizedBox(height: 16),
                const HairlineDivider(),
                const SizedBox(height: 22),

                Text(
                  'ABOUT BRAINTWIST',
                  style: BrainTypography.sectionEyebrow(p.accent),
                ),
                const SizedBox(height: 10),
                Text(
                  'BrainTwist is a completely offline brain-training puzzle publication designed around logic, number patterns, mathematical reasoning, and lateral thinking.',
                  style: BrainTypography.body(p.inkSecondary),
                ),
                const SizedBox(height: 12),
                Text(
                  'Version ${AppConstants.appVersion} • 100% Offline • No Ads or Tracking',
                  style: BrainTypography.caption(p.inkMuted),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

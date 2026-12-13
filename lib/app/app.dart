import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../shared/providers/app_providers.dart';
import '../shared/widgets/main_shell.dart';
import 'theme/app_theme.dart';

class AttendRaApp extends ConsumerWidget {
  const AttendRaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(appDataProvider);

    final themeModeStr =
        dataAsync.value?.settings.themeMode ?? 'system';

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: AppTheme.parseThemeMode(themeModeStr),
      home: dataAsync.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (err, _) => Scaffold(
          body: Center(child: Text('Failed to initialize AttendRA: $err')),
        ),
        data: (data) {
          if (!data.settings.onboardingCompleted ||
              data.activeSession == null) {
            return const OnboardingScreen();
          }
          return const MainShell();
        },
      ),
    );
  }
}

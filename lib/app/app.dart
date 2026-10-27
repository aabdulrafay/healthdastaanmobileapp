import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/router/app_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/global_error_boundary.dart';
import 'package:healthdastaan/core/utils/offline_banner.dart';

/// Root Application Widget configuring theme, routing, localization,
/// offline status overlay, and global error boundaries.
class HealthDastaanApp extends ConsumerWidget {
  const HealthDastaanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final currentLocale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final config = ref.watch(appConfigProvider);

    return GlobalErrorBoundary(
      child: MaterialApp.router(
        title: config.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(locale: currentLocale),
        darkTheme: AppTheme.darkTheme(locale: currentLocale),
        themeMode: themeMode,
        routerConfig: router,
        locale: currentLocale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) {
          return OfflineBanner(
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}

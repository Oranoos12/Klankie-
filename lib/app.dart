import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:klankie/core/constants/texts.dart';
import 'package:klankie/core/router/app_router.dart';
import 'package:klankie/core/theme/style.dart';
import 'package:klankie/shared/widgets/flying_star.dart';

// De app zelf: thema, router en de tik-tracker.
// Welk scherm eerst komt (welkom of start), beslist de router.
class KlankieApp extends ConsumerWidget {
  const KlankieApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: Texts.appTitle,
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      routerConfig: ref.watch(routerProvider),
      // Elke tik onthouden, zodat de vliegende ster daar kan vertrekken.
      builder: (BuildContext context, Widget? child) {
        return TapTracker(child: child!);
      },
    );
  }
}

ThemeData appTheme() {
  return ThemeData(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.orange),
    fontFamily: 'Nunito',
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class MozhiApp extends ConsumerWidget {
  const MozhiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Probe voice availability in the background from launch (a no-op while
    // voice is off) so 🔊 controls and the first session see a settled answer.
    ref.listen(audioAvailableProvider, (_, _) {});
    return MaterialApp.router(
      title: 'Mozhi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}

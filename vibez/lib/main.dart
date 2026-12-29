import 'package:audio_engine/audio_engine.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';

import 'core/core_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.dev.vibez.channel.audio',
    androidNotificationChannelName: 'VIBEZ Audio Playback',
    androidNotificationOngoing: true,
  );

  runApp(const ProviderScope(child: VibezApp()));
}

class VibezApp extends ConsumerWidget {
  const VibezApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'VIBEZ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}

import 'package:audio_engine/audio_engine.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core_app.dart';

extension VibezContextX on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  void showVibezSnack(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(this)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: AppColors.surfaceLight,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.pillBorder),
          action: action,
        ),
      );
  }

  /// एक ही कॉल में गाना प्ले करें, Stats अपडेट करें और Full Player खोलें
  void playAndOpenPlayer(WidgetRef ref, Track track, {List<Track>? queue}) {
    HapticFeedback.lightImpact();
    ref.read(audioEngineProvider).playTrack(track, contextQueue: queue);
    ref.read(recentlyPlayedProvider.notifier).addTrack(track);
    ref.read(statsProvider.notifier).recordPlay(track);
    push(
      AppRoutes.player,
      extra: PlayerRouteArgs(
        track: track,
        loadFromStream: false,
        queueContext: queue,
      ),
    );
  }
}

extension DurationFormatX on Duration {
  String get toMmSs {
    final m = inMinutes.toString().padLeft(2, '0');
    final s = (inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

extension StringHelperX on String {
  String get initialLetter => trim().isNotEmpty ? trim()[0].toUpperCase() : 'V';
}

import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart' hide RepeatMode;
import 'package:audio_engine/audio_engine.dart';

class PlayerControlDockWidget extends ConsumerWidget {
  const PlayerControlDockWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(audioEngineProvider);

    return ClipRRect(
      borderRadius: AppRadius.pillBorder,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: context.glassBox(radius: AppRadius.pill),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: engine.toggleShuffle,
                icon: Icon(
                  Icons.shuffle_rounded,
                  color: engine.shuffle ? AppColors.accent : AppColors.muted,
                ),
              ),
              IconButton(
                onPressed: engine.previous,
                icon: const Icon(
                  Icons.skip_previous_rounded,
                  color: AppColors.ink,
                  size: 32,
                ),
              ),
              StreamBuilder<PlayerState>(
                stream: engine.player.playerStateStream,
                builder: (context, snapshot) {
                  final state = snapshot.data;
                  final isPlaying = state?.playing ?? engine.player.playing;
                  final procState = state?.processingState;

                  final showSpinner =
                      !isPlaying &&
                      (engine.isLoadingTrack ||
                          procState == ProcessingState.loading ||
                          procState == ProcessingState.buffering);

                  return GestureDetector(
                    onTap: showSpinner
                        ? null
                        : () {
                            HapticFeedback.mediumImpact();
                            engine.togglePlayPause();
                          },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 64,
                      height: 64,
                      decoration: context.accentGlowBox(radius: 32),
                      child: showSpinner
                          ? const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              ),
                            )
                          : Icon(
                              isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 34,
                              color: Colors.white,
                            ),
                    ),
                  );
                },
              ),
              IconButton(
                onPressed: engine.next,
                icon: const Icon(
                  Icons.skip_next_rounded,
                  color: AppColors.ink,
                  size: 32,
                ),
              ),
              IconButton(
                onPressed: engine.cycleRepeat,
                icon: Icon(
                  engine.repeat == RepeatMode.one
                      ? Icons.repeat_one_rounded
                      : Icons.repeat_rounded,
                  color: engine.repeat != RepeatMode.off
                      ? AppColors.accent
                      : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

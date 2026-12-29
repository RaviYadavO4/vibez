import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';

import 'shell_widgets.dart';

class MiniContentRowWidget extends ConsumerWidget {
  final Track track;
  final double dragOffset;
  final int slideDirection;

  const MiniContentRowWidget({
    super.key,
    required this.track,
    required this.dragOffset,
    required this.slideDirection,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final manager = ref.watch(audioEngineProvider);

    return StreamBuilder<PlayerState>(
      stream: manager.player.playerStateStream,
      builder: (_, snapshot) {
        final playing = snapshot.data?.playing ?? false;
        final dragOpacity = (1.0 - (dragOffset.abs() / 110.0)).clamp(0.35, 1.0);

        return Row(
          children: [
            Expanded(
              child: ClipRect(
                child: AnimatedContainer(
                  duration: Duration(milliseconds: dragOffset == 0 ? 220 : 0),
                  curve: Curves.easeOutCubic,
                  transform: Matrix4.translationValues(dragOffset, 0, 0),
                  child: Opacity(
                    opacity: dragOpacity,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final isIncoming =
                            child.key == ValueKey('inner_${track.id}');
                        return SlideTransition(
                          position: animation.drive(
                            Tween<Offset>(
                              begin: Offset(
                                isIncoming
                                    ? (0.35 * slideDirection)
                                    : (-0.35 * slideDirection),
                                0.0,
                              ),
                              end: Offset.zero,
                            ),
                          ),
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                      child: _MiniTrackMeta(track: track, isPlaying: playing),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            MiniPlayPauseButtonWidget(isPlaying: playing),
          ],
        );
      },
    );
  }
}

class _MiniTrackMeta extends StatelessWidget {
  final Track track;
  final bool isPlaying;

  const _MiniTrackMeta({required this.track, required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    return Row(
      key: ValueKey('inner_${track.id}'),
      children: [
        MiniSpinningVinylWidget(track: track, isPlaying: isPlaying),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (isPlaying) ...[
                    MiniEqualizerBarsWidget(isPlaying: isPlaying),
                    const SizedBox(width: 6),
                  ],
                  Expanded(
                    child: Text(
                      track.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 1.5),
              Text(
                track.artist,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted.withValues(alpha: 0.9),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

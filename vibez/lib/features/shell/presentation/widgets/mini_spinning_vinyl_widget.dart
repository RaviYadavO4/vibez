import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';

class MiniSpinningVinylWidget extends ConsumerStatefulWidget {
  final Track track;
  final bool isPlaying;

  const MiniSpinningVinylWidget({
    super.key,
    required this.track,
    required this.isPlaying,
  });

  @override
  ConsumerState<MiniSpinningVinylWidget> createState() =>
      _MiniSpinningVinylWidgetState();
}

class _MiniSpinningVinylWidgetState
    extends ConsumerState<MiniSpinningVinylWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    if (widget.isPlaying) _spinController.repeat();
  }

  @override
  void didUpdateWidget(covariant MiniSpinningVinylWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_spinController.isAnimating) {
      _spinController.repeat();
    } else if (!widget.isPlaying && _spinController.isAnimating) {
      _spinController.stop();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(audioEngineProvider);

    return Hero(
      tag: 'player_artwork_${widget.track.id}',
      child: SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            StreamBuilder<Duration>(
              stream: engine.player.positionStream,
              builder: (_, posSnap) {
                final pos = posSnap.data ?? Duration.zero;
                final totalDur =
                    engine.player.duration ??
                    Duration(seconds: widget.track.duration);
                final maxMs = totalDur.inMilliseconds > 0
                    ? totalDur.inMilliseconds
                    : 1;
                final progress = (pos.inMilliseconds / maxMs).clamp(0.0, 1.0);

                return SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 2.2,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                  ),
                );
              },
            ),
            RotationTransition(
              turns: _spinController,
              child: TrackArtworkWidget(
                track: widget.track,
                size: 36,
                isCircular: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

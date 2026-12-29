import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';

class MiniPlayPauseButtonWidget extends ConsumerWidget {
  final bool isPlaying;
  const MiniPlayPauseButtonWidget({super.key, required this.isPlaying});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(audioEngineProvider);

    if (engine.isLoadingTrack) {
      return const Padding(
        padding: EdgeInsets.all(8.0),
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: AppColors.accent,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: engine.togglePlayPause,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.accent,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.45),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(
          isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 21,
        ),
      ),
    );
  }
}

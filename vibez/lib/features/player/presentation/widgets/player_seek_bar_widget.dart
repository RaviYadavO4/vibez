import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:vibez/core/core_app.dart';

class PlayerSeekBarWidget extends ConsumerWidget {
  final Track track;
  const PlayerSeekBarWidget({super.key, required this.track});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(audioEngineProvider);

    return StreamBuilder<Duration>(
      stream: engine.player.positionStream,
      builder: (_, snap) {
        final pos = snap.data ?? Duration.zero;
        final dur = engine.player.duration ?? Duration(seconds: track.duration);
        final maxSec = dur.inSeconds > 0 ? dur.inSeconds.toDouble() : 1.0;

        return Column(
          children: [
            Slider(
              value: pos.inSeconds.toDouble().clamp(0, maxSec),
              max: maxSec,
              activeColor: AppColors.accent,
              inactiveColor: Colors.white12,
              onChanged: (v) =>
                  engine.player.seek(Duration(seconds: v.toInt())),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  pos.toMmSs,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
                Text(
                  dur.toMmSs,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

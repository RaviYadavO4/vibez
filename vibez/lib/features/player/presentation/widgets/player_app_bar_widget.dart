import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:vibez/shared/shared_widgets.dart';

import 'player_audio_sheets.dart';

class PlayerAppBarWidget extends ConsumerWidget implements PreferredSizeWidget {
  final Color glowColor;
  final Track activeTrack;

  const PlayerAppBarWidget({
    super.key,
    required this.glowColor,
    required this.activeTrack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(audioEngineProvider);

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: Padding(
        padding: const EdgeInsets.all(10),
        child: VibezCircleIconButton(
          icon: Icons.keyboard_arrow_down_rounded,
          iconSize: 24,
          onTap: () => context.pop(),
        ),
      ),
      title: Column(
        children: [
          const Text(
            'NOW PLAYING',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.8,
              color: Colors.white70,
            ),
          ),
          if (engine.queue.length > 1)
            Text(
              '${engine.currentIndex + 1} of ${engine.queue.length}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: glowColor.withValues(alpha: 0.9),
              ),
            ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: VibezCircleIconButton(
            icon: Icons.more_horiz_rounded,
            size: 36,
            onTap: () =>
                PlayerAudioSheets.showOptions(context, engine, activeTrack),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vibez/core/core_app.dart';

import 'player_audio_sheets.dart';

class PlayerTrackInfoWidget extends ConsumerWidget {
  final Track track;
  const PlayerTrackInfoWidget({super.key, required this.track});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(audioEngineProvider);
    final favs = ref.watch(favoritesProvider);
    final isFav = favs.contains(track.id);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    track.artist,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.muted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                ref.read(favoritesProvider.notifier).toggle(track.id);
              },
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? AppColors.accent : AppColors.ink,
                size: 26,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _ActionChip(
              icon: Icons.queue_music_rounded,
              label: 'Queue',
              onTap: () => PlayerAudioSheets.showQueue(context, engine),
            ),
            _ActionChip(
              icon: Icons.playlist_add_rounded,
              label: 'Save',
              onTap: () => PlayerAudioSheets.showAddToPlaylist(context, track),
            ),
            _ActionChip(
              icon: Icons.lyrics_outlined,
              label: 'Lyrics',
              onTap: () => PlayerAudioSheets.showLyrics(context, track),
            ),
            _ActionChip(
              icon: Icons.share_rounded,
              label: 'Share',
              onTap: () => Share.share(
                '🎵 Listening to "${track.title}" by ${track.artist} on VIBEZ!\n${track.streamUrl}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: context.glassBox(radius: AppRadius.pill),
        child: Row(
          children: [
            Icon(icon, size: 14, color: AppColors.accent),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

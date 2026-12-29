import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:vibez/core/core_app.dart';

class UserPlaylistHeaderWidget extends ConsumerWidget {
  final UserPlaylist playlist;
  const UserPlaylistHeaderWidget({super.key, required this.playlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.ink,
              size: 20,
            ),
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  playlist.name,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${playlist.tracks.length} tracks • Swipe left to remove',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (playlist.tracks.isNotEmpty)
            GestureDetector(
              onTap: () => context.playAndOpenPlayer(
                ref,
                playlist.tracks.first,
                queue: playlist.tracks,
              ),
              child: Container(
                width: 40,
                height: 40,
                margin: const EdgeInsets.only(right: 8),
                decoration: const BoxDecoration(
                  gradient: AppGradients.orange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.accent,
              size: 22,
            ),
            onPressed: () {
              ref
                  .read(userPlaylistsProvider.notifier)
                  .deletePlaylist(playlist.id);
              context.pop();
            },
          ),
        ],
      ),
    );
  }
}

class UserPlaylistSwipeTileWidget extends ConsumerWidget {
  final Track track;
  final UserPlaylist playlist;

  const UserPlaylistSwipeTileWidget({
    super.key,
    required this.track,
    required this.playlist,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(audioEngineProvider);

    return Dismissible(
      key: ValueKey('pl_${playlist.id}_${track.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: const EdgeInsets.only(right: 18),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 22,
        ),
      ),
      onDismissed: (_) {
        ref
            .read(userPlaylistsProvider.notifier)
            .toggleTrack(playlist.id, track);
        context.showVibezSnack(
          'Removed "${track.title}"',
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.accent,
            onPressed: () => ref
                .read(userPlaylistsProvider.notifier)
                .toggleTrack(playlist.id, track),
          ),
        );
      },
      child: TrackTile(
        track: track,
        isPlaying: engine.currentTrack?.id == track.id,
        onTap: () =>
            context.playAndOpenPlayer(ref, track, queue: playlist.tracks),
      ),
    );
  }
}

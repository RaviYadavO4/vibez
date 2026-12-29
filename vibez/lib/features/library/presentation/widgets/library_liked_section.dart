import 'dart:math';

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:vibez/core/core_app.dart';

class LibraryLikedHeaderWidget extends ConsumerWidget {
  final List<Track> favorites;
  const LibraryLikedHeaderWidget({super.key, required this.favorites});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
      child: Row(
        children: [
          const Text(
            'Liked Songs',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const Spacer(),
          if (favorites.isNotEmpty)
            GestureDetector(
              onTap: () {
                final shuffled = List<Track>.from(favorites)..shuffle(Random());
                context.playAndOpenPlayer(ref, shuffled.first, queue: shuffled);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: context.accentGlowBox(),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.shuffle_rounded, size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'Shuffle',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LibraryLikedTileWidget extends ConsumerWidget {
  final Track track;
  final List<Track> favoritesQueue;

  const LibraryLikedTileWidget({
    super.key,
    required this.track,
    required this.favoritesQueue,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(audioEngineProvider);

    return Dismissible(
      key: ValueKey('fav_${track.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: const EdgeInsets.only(right: 20),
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
        ref.read(favoritesProvider.notifier).toggle(track.id);
        context.showVibezSnack(
          'Removed "${track.title}" from Liked',
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.accent,
            onPressed: () =>
                ref.read(favoritesProvider.notifier).toggle(track.id),
          ),
        );
      },
      child: TrackTile(
        track: track,
        isPlaying: engine.currentTrack?.id == track.id,
        isFavorite: true,
        showFavoriteButton: true,
        onFavoriteTap: () =>
            ref.read(favoritesProvider.notifier).toggle(track.id),
        onTap: () =>
            context.playAndOpenPlayer(ref, track, queue: favoritesQueue),
      ),
    );
  }
}

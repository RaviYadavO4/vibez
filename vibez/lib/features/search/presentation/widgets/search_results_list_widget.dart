import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:data/data.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:vibez/core/core_app.dart';
import 'package:vibez/shared/shared_widgets.dart';

class SearchResultsListWidget extends ConsumerWidget {
  final List<Track> tracks;
  final List<Artist> artists;

  const SearchResultsListWidget({
    super.key,
    required this.tracks,
    required this.artists,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(audioEngineProvider);
    final favs = ref.watch(favoritesProvider);

    if (tracks.isEmpty && artists.isEmpty) {
      return const Center(
        child: AnimatedEmptyTracks(
          icon: Icons.search_off_rounded,
          title: 'No Results Found',
          subtitle: 'Try searching for another song, artist or mood',
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 185),
      physics: const BouncingScrollPhysics(),
      children: [
        if (artists.isNotEmpty) ...[
          const VibezSectionHeader(
            title: 'Artists',
            padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
          ),
          SizedBox(
            height: 92,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: artists.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, i) {
                final ar = artists[i];
                return GestureDetector(
                  onTap: () => context.push(
                    AppRoutes.detail,
                    extra: DetailRouteArgs(
                      title: ar.name,
                      subtitle: 'ARTIST',
                      imageUrl: ar.avatarUrl,
                      description: ar.bio,
                      tracksFuture: ref
                          .read(musicRepositoryProvider)
                          .getArtistTracks(ar.id),
                      isCircularImage: true,
                    ),
                  ),
                  child: SizedBox(
                    width: 70,
                    child: Column(
                      children: [
                        ClipOval(
                          child: Image.network(
                            ar.avatarUrl,
                            width: 58,
                            height: 58,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 58,
                              height: 58,
                              color: AppColors.surfaceLight,
                              child: const Icon(
                                Icons.person_rounded,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          ar.name,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        const VibezSectionHeader(
          title: 'Songs',
          padding: EdgeInsets.fromLTRB(20, 0, 20, 6),
        ),
        ...tracks.map(
          (track) => TrackTile(
            track: track,
            isPlaying: engine.currentTrack?.id == track.id,
            isFavorite: favs.contains(track.id),
            showFavoriteButton: true,
            onFavoriteTap: () =>
                ref.read(favoritesProvider.notifier).toggle(track.id),
            onTap: () => context.playAndOpenPlayer(ref, track, queue: tracks),
          ),
        ),
      ],
    );
  }
}

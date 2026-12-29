import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:data/data.dart';
import 'package:go_router/go_router.dart';
import 'package:vibez/core/core_app.dart';

class HomePlaylistsCarousel extends ConsumerWidget {
  final int selectedChip;
  const HomePlaylistsCarousel({super.key, required this.selectedChip});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userPlaylists = ref.watch(userPlaylistsProvider);
    final playlistsAsync = ref.watch(trendingPlaylistsProvider);

    if (selectedChip == 3 && userPlaylists.isNotEmpty) {
      return _UserPlaylistsRow(userPlaylists: userPlaylists);
    }

    return playlistsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (playlists) {
        if (playlists.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 6),
          child: SizedBox(
            height: 215,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: playlists.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final pl = playlists[index];
                final heroTag = 'detail_cover_${pl.id}';
                return GestureDetector(
                  onTap: () => context.push(
                    AppRoutes.detail,
                    extra: DetailRouteArgs(
                      title: pl.name,
                      subtitle: 'PLAYLIST',
                      imageUrl: pl.coverUrl,
                      description: pl.description,
                      tracks: pl.tracks,
                      heroTag: heroTag,
                      tracksFuture: pl.tracks.isEmpty
                          ? ref
                                .read(musicRepositoryProvider)
                                .getPlaylistTracks(pl.id)
                          : null,
                    ),
                  ),
                  child: SizedBox(
                    width: 162,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Hero(
                            tag: heroTag,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: AppColors.surfaceLight,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.4),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.network(
                                  pl.coverUrl,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Center(
                                    child: Icon(
                                      Icons.album_rounded,
                                      color: AppColors.muted,
                                      size: 42,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          pl.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pl.description,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.muted,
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
        );
      },
    );
  }
}

class _UserPlaylistsRow extends StatelessWidget {
  final List<UserPlaylist> userPlaylists;
  const _UserPlaylistsRow({required this.userPlaylists});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: SizedBox(
        height: 215,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: userPlaylists.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (context, index) {
            final pl = userPlaylists[index];
            return GestureDetector(
              onTap: () => context.push(AppRoutes.userPlaylist, extra: pl),
              child: SizedBox(
                width: 162,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: AppGradients.orange,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: _buildCover(pl),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      pl.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pl.tracks.length} songs',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCover(UserPlaylist pl) {
    if (pl.tracks.isEmpty) {
      return const Icon(
        Icons.queue_music_rounded,
        color: Colors.white,
        size: 48,
      );
    }
    if (pl.tracks.length >= 4) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemCount: 4,
          itemBuilder: (_, i) => TrackArtworkWidget(
            track: pl.tracks[i],
            size: 81,
            borderRadius: 0,
          ),
        ),
      );
    }
    return TrackArtworkWidget(
      track: pl.tracks.first,
      size: 162,
      borderRadius: 20,
    );
  }
}

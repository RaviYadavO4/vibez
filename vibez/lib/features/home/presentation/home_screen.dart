import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:vibez/core/core_app.dart';
import 'package:vibez/shared/shared_widgets.dart';

import 'widgets/home_header.dart';
import 'widgets/home_filter_chips.dart';
import 'widgets/home_playlists_carousel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedChip = 0;

  @override
  Widget build(BuildContext context) {
    final trendingAsync = ref.watch(trendingTracksProvider);
    final favIds = ref.watch(favoritesProvider);
    final recent = ref.watch(recentlyPlayedProvider);
    final playlists = ref.watch(userPlaylistsProvider);
    final engine = ref.watch(audioEngineProvider);

    return Material(
      type: MaterialType.transparency,
      child: AppBackground(
        glowAlignment: const Alignment(0.65, -0.92),
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(trendingTracksProvider);
              ref.invalidate(trendingPlaylistsProvider);
            },
            color: AppColors.accent,
            backgroundColor: AppColors.surface,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                const SliverToBoxAdapter(child: HomeHeader()),
                SliverToBoxAdapter(
                  child: HomeFilterChips(
                    selectedIndex: _selectedChip,
                    onSelected: (i) => setState(() => _selectedChip = i),
                  ),
                ),
                trendingAsync.when(
                  loading: () =>
                      const SliverToBoxAdapter(child: HomeShimmerSkeleton()),
                  error: (err, _) => SliverToBoxAdapter(
                    child: AnimatedEmptyTracks(
                      icon: Icons.cloud_off_rounded,
                      title: 'Failed to Load Tracks',
                      subtitle: err.toString(),
                    ),
                  ),
                  data: (trending) {
                    final tracks = _filterTracks(
                      trending,
                      favIds,
                      recent,
                      playlists,
                    );
                    return SliverMainAxisGroup(
                      slivers: [
                        SliverToBoxAdapter(
                          child: HomePlaylistsCarousel(
                            selectedChip: _selectedChip,
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: VibezSectionHeader(
                            title: _selectedChip == 2
                                ? 'Liked Songs'
                                : (_selectedChip == 3
                                      ? 'Playlist Tracks'
                                      : 'Trending Songs'),
                          ),
                        ),
                        if (tracks.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(36),
                              child: Center(
                                child: Text(
                                  _selectedChip == 2
                                      ? 'No liked songs yet. Tap ❤️ on any song!'
                                      : 'No tracks available right now',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          SliverList(
                            delegate: SliverChildBuilderDelegate((_, index) {
                              final track = tracks[index];
                              return TrackTile(
                                track: track,
                                isPlaying: engine.currentTrack?.id == track.id,
                                isFavorite: favIds.contains(track.id),
                                showFavoriteButton: true,
                                onFavoriteTap: () => ref
                                    .read(favoritesProvider.notifier)
                                    .toggle(track.id),
                                onTap: () => context.playAndOpenPlayer(
                                  ref,
                                  track,
                                  queue: tracks,
                                ),
                              );
                            }, childCount: tracks.length),
                          ),
                      ],
                    );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 185)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Track> _filterTracks(
    List<Track> trending,
    Set<String> favIds,
    List<Track> recent,
    List<UserPlaylist> playlists,
  ) {
    if (_selectedChip == 1 && trending.length > 5) {
      return trending.take(12).toList();
    }
    if (_selectedChip == 2) {
      final pool = <String, Track>{
        for (final t in trending) t.id: t,
        for (final t in recent) t.id: t,
        for (final pl in playlists)
          for (final t in pl.tracks) t.id: t,
      };
      return pool.values.where((t) => favIds.contains(t.id)).toList();
    }
    if (_selectedChip == 3) {
      final plTracks = playlists.expand((pl) => pl.tracks).toList();
      if (plTracks.isNotEmpty) return plTracks;
    }
    return trending;
  }
}

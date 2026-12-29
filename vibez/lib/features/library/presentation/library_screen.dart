import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:vibez/core/core_app.dart';

import 'widgets/library_widgets.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final favIds = ref.watch(favoritesProvider);
    final playlists = ref.watch(userPlaylistsProvider);
    final recent = ref.watch(recentlyPlayedProvider);
    final trending = ref.watch(trendingTracksProvider).value ?? [];
    final deviceTracks = ref.watch(localMp3Provider).value ?? [];

    final pool = <String, Track>{
      for (final t in trending) t.id: t,
      for (final t in recent) t.id: t,
      for (final pl in playlists)
        for (final t in pl.tracks) t.id: t,
    };
    final favorites = pool.values.where((t) => favIds.contains(t.id)).toList();

    return Material(
      type: MaterialType.transparency,
      child: AppBackground(
        glowAlignment: const Alignment(0.75, -0.85),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const LibraryHeaderWidget(),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: LibraryTabPillsWidget(
                  selectedIndex: _selectedTab,
                  likedCount: favorites.length,
                  playlistCount: playlists.length,
                  deviceCount: deviceTracks.length,
                  onChanged: (idx) => setState(() => _selectedTab = idx),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: CustomScrollView(
                    key: ValueKey<int>(_selectedTab),
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      if (_selectedTab == 0)
                        const SliverToBoxAdapter(
                          child: LibraryStatsCardWidget(),
                        ),
                      if (_selectedTab == 0 || _selectedTab == 2)
                        const SliverToBoxAdapter(
                          child: LibraryPlaylistsRowWidget(),
                        ),
                      if (_selectedTab == 0 || _selectedTab == 3)
                        LibraryDeviceMusicSection(
                          maxPreviewItems: _selectedTab == 0 ? 3 : null,
                          onSeeAll: () => setState(() => _selectedTab = 3),
                        ),
                      if (_selectedTab == 0 || _selectedTab == 1) ...[
                        SliverToBoxAdapter(
                          child: LibraryLikedHeaderWidget(favorites: favorites),
                        ),
                        if (favorites.isEmpty)
                          const SliverToBoxAdapter(
                            child: AnimatedEmptyTracks(
                              icon: Icons.favorite_rounded,
                              title: 'Your Favorites Live Here',
                              subtitle: 'Tap the heart icon on any song to save it here',
                            ),
                          )
                        else
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (_, i) => LibraryLikedTileWidget(
                                track: favorites[i],
                                favoritesQueue: favorites,
                              ),
                              childCount: favorites.length,
                            ),
                          ),
                      ],
                      const SliverToBoxAdapter(child: SizedBox(height: 185)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

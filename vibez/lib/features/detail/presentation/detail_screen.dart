import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:vibez/core/core_app.dart';
import 'package:vibez/shared/shared_widgets.dart';

import '../../shell/presentation/widgets/vibez_mini_player.dart';
import 'widgets/detail_header_widget.dart';

class DetailScreen extends ConsumerStatefulWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final String description;
  final List<Track> tracks;
  final Future<List<Track>>? tracksFuture;
  final bool isCircularImage;
  final String? heroTag;

  const DetailScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.description,
    this.tracks = const [],
    this.tracksFuture,
    this.isCircularImage = false,
    this.heroTag,
  });

  @override
  ConsumerState<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends ConsumerState<DetailScreen> {
  late List<Track> _loadedTracks;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadedTracks = widget.tracks;
    if (widget.tracksFuture != null && _loadedTracks.isEmpty) {
      _loadAsyncTracks();
    }
  }

  Future<void> _loadAsyncTracks() async {
    setState(() => _isLoading = true);
    final fetched = await widget.tracksFuture!;
    if (!mounted) return;
    setState(() {
      _loadedTracks = fetched;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(audioEngineProvider);
    final favs = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          AppBackground(
            glowAlignment: const Alignment(0.65, 0.85),
            glowRadius: 1.3,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 330,
                  pinned: true,
                  backgroundColor: AppColors.background,
                  leading: Padding(
                    padding: const EdgeInsets.all(8),
                    child: VibezCircleIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      iconColor: Colors.white,
                      iconSize: 18,
                      onTap: () => context.pop(),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: DetailHeaderWidget(
                      title: widget.title,
                      imageUrl: widget.imageUrl,
                      description: widget.description,
                      tracks: _loadedTracks,
                      heroTag: widget.heroTag,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                if (_isLoading)
                  const SliverToBoxAdapter(
                    child: TracksShimmerList(itemCount: 5),
                  )
                else if (_loadedTracks.isEmpty)
                  SliverToBoxAdapter(
                    child: AnimatedEmptyTracks(
                      title: 'No Tracks Found',
                      subtitle:
                          '${widget.title} hasn’t published any tracks yet',
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate((_, index) {
                      final track = _loadedTracks[index];
                      return TrackTile(
                        track: track,
                        isPlaying: engine.currentTrack?.id == track.id,
                        isFavorite: favs.contains(track.id),
                        showFavoriteButton: true,
                        onFavoriteTap: () => ref
                            .read(favoritesProvider.notifier)
                            .toggle(track.id),
                        onTap: () => context.playAndOpenPlayer(
                          ref,
                          track,
                          queue: _loadedTracks,
                        ),
                      );
                    }, childCount: _loadedTracks.length),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 140)),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: VibezMiniPlayer(),
          ),
        ],
      ),
    );
  }
}

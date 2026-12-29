import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:vibez/core/core_app.dart';
import 'package:vibez/shared/shared_widgets.dart';

class LibraryPlaylistsRowWidget extends ConsumerWidget {
  const LibraryPlaylistsRowWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(userPlaylistsProvider);

    if (playlists.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: context.glassBox(radius: AppRadius.md),
          child: const Row(
            children: [
              Icon(
                Icons.queue_music_rounded,
                color: AppColors.accent,
                size: 24,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Create your first custom playlist using + New',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final gradients = [
      AppGradients.orange,
      AppGradients.purple,
      AppGradients.teal,
      AppGradients.pink,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const VibezSectionHeader(
          title: 'Playlists',
          padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
        ),
        SizedBox(
          height: 152,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: playlists.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final pl = playlists[index];
              final grad = gradients[index % gradients.length];
              return GestureDetector(
                onTap: () => context.push(AppRoutes.userPlaylist, extra: pl),
                child: SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: grad,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: LibraryPlaylistCoverWidget(playlist: pl),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pl.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${pl.tracks.length} tracks',
                        style: const TextStyle(
                          fontSize: 11,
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
      ],
    );
  }
}

class LibraryPlaylistCoverWidget extends StatelessWidget {
  final UserPlaylist playlist;
  const LibraryPlaylistCoverWidget({super.key, required this.playlist});

  @override
  Widget build(BuildContext context) {
    if (playlist.tracks.isEmpty) {
      return const Icon(
        Icons.queue_music_rounded,
        color: Colors.white,
        size: 36,
      );
    }
    if (playlist.tracks.length >= 4) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemCount: 4,
          itemBuilder: (_, i) => TrackArtworkWidget(
            track: playlist.tracks[i],
            size: 60,
            borderRadius: 0,
          ),
        ),
      );
    }
    return TrackArtworkWidget(
      track: playlist.tracks.first,
      size: 120,
      borderRadius: 18,
    );
  }
}

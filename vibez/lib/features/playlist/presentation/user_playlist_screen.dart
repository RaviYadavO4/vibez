import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:vibez/core/core_app.dart';

import '../../shell/presentation/widgets/vibez_mini_player.dart';
import 'widgets/user_playlist_widgets.dart';

class UserPlaylistScreen extends ConsumerWidget {
  final UserPlaylist playlist;
  const UserPlaylistScreen({super.key, required this.playlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(userPlaylistsProvider);
    final current = playlists.firstWhere(
      (p) => p.id == playlist.id,
      orElse: () => playlist,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          AppBackground(
            glowAlignment: const Alignment(0.65, -0.85),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  UserPlaylistHeaderWidget(playlist: current),
                  Expanded(
                    child: current.tracks.isEmpty
                        ? const Center(
                            child: AnimatedEmptyTracks(
                              icon: Icons.queue_music_rounded,
                              title: 'Playlist is Empty',
                              subtitle: 'Tap Save on the player screen to add songs here',
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(top: 6, bottom: 120),
                            itemCount: current.tracks.length,
                            itemBuilder: (_, index) =>
                                UserPlaylistSwipeTileWidget(
                                  track: current.tracks[index],
                                  playlist: current,
                                ),
                          ),
                  ),
                ],
              ),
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

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:vibez/core/core_app.dart';

class LibraryDeviceMusicSection extends ConsumerWidget {
  final int? maxPreviewItems;
  final VoidCallback? onSeeAll;

  const LibraryDeviceMusicSection({
    super.key,
    this.maxPreviewItems,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localAsync = ref.watch(localMp3Provider);
    final allTracks = localAsync.value ?? [];
    final engine = ref.watch(audioEngineProvider);

    final displayed =
        (maxPreviewItems != null && allTracks.length > maxPreviewItems!)
        ? allTracks.take(maxPreviewItems!).toList()
        : allTracks;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              children: [
                const Text(
                  'Device MP3 Songs',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const Spacer(),
                if (maxPreviewItems != null &&
                    allTracks.length > maxPreviewItems! &&
                    onSeeAll != null)
                  GestureDetector(
                    onTap: onSeeAll,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Text(
                        'See all (${allTracks.length})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                GestureDetector(
                  onTap: localAsync.isLoading
                      ? null
                      : () => ref.read(localMp3Provider.notifier).scanPhone(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: context.glassBox(radius: AppRadius.pill),
                    child: Text(
                      localAsync.isLoading ? 'Scanning...' : 'Scan',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (displayed.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: context.glassBox(radius: AppRadius.md),
                child: const Text(
                  'Tap "Scan" to load offline MP3 songs stored on your device.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                ),
              ),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate((_, i) {
              final track = displayed[i];
              return TrackTile(
                track: track,
                isPlaying: engine.currentTrack?.id == track.id,
                onTap: () =>
                    context.playAndOpenPlayer(ref, track, queue: allTracks),
              );
            }, childCount: displayed.length),
          ),
      ],
    );
  }
}

import '../../design_system.dart';

class TrackTile extends StatelessWidget {
  final Track track;
  final bool isPlaying;
  final bool isFavorite;
  final bool showFavoriteButton;
  final VoidCallback onTap;
  final VoidCallback? onFavoriteTap;

  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.isPlaying = false,
    this.isFavorite = false,
    this.showFavoriteButton = false,
    this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        child: Row(
          children: [
            Hero(
              tag: 'track_art_${track.id}',
              child: TrackArtworkWidget(
                track: track,
                size: 52,
                borderRadius: 12,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isPlaying ? AppColors.accent : AppColors.ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    track.artist,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isPlaying)
              const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(
                  Icons.graphic_eq_rounded,
                  color: AppColors.accent,
                  size: 20,
                ),
              ),
            if (showFavoriteButton)
              IconButton(
                onPressed: onFavoriteTap,
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? AppColors.accent : AppColors.muted,
                  size: 20,
                ),
              )
            else
              Text(
                TrackTileWidgets.formatDuration(track.duration),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

import '../../design_system.dart';

class TrackArtworkWidget extends StatelessWidget {
  final Track track;
  final double size;
  final double borderRadius;
  final bool isCircular;

  const TrackArtworkWidget({
    super.key,
    required this.track,
    required this.size,
    this.borderRadius = 12,
    this.isCircular = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLocal = track.id.startsWith('local_');
    final localNumericId = isLocal
        ? int.tryParse(track.id.replaceFirst('local_', ''))
        : null;

    Widget art;
    if (localNumericId != null) {
      art = QueryArtworkWidget(
        id: localNumericId,
        type: ArtworkType.AUDIO,
        artworkWidth: size,
        artworkHeight: size,
        artworkFit: BoxFit.cover,
        artworkBorder: BorderRadius.circular(
          isCircular ? size / 2 : borderRadius,
        ),
        nullArtworkWidget: TrackTileWidgets.fallbackArt(size: size),
      );
    } else if (track.artworkUrl.isNotEmpty) {
      art = Image.network(
        track.artworkUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => TrackTileWidgets.fallbackArt(size: size),
      );
    } else {
      art = TrackTileWidgets.fallbackArt(size: size);
    }

    if (isCircular) {
      return ClipOval(
        child: SizedBox(width: size, height: size, child: art),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: size, height: size, child: art),
    );
  }
}

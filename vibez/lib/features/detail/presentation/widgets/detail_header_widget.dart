import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:vibez/core/core_app.dart';

class DetailHeaderWidget extends ConsumerStatefulWidget {
  final String title;
  final String imageUrl;
  final String description;
  final List<Track> tracks;
  final String? heroTag;

  const DetailHeaderWidget({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.description,
    required this.tracks,
    this.heroTag,
  });

  @override
  ConsumerState<DetailHeaderWidget> createState() => _DetailHeaderWidgetState();
}

class _DetailHeaderWidgetState extends ConsumerState<DetailHeaderWidget> {
  bool _isLiked = false;

  @override
  Widget build(BuildContext context) {
    final coverWidget = widget.imageUrl.isNotEmpty
        ? Image.network(
            widget.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                _FallbackCover(initial: widget.title.initialLetter),
          )
        : _FallbackCover(initial: widget.title.initialLetter);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.heroTag != null)
          Hero(tag: widget.heroTag!, child: coverWidget)
        else
          coverWidget,
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.25),
                Colors.transparent,
                AppColors.background.withValues(alpha: 0.85),
                AppColors.background,
              ],
              stops: const [0.0, 0.45, 0.85, 1.0],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 14,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        widget.description,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => setState(() => _isLiked = !_isLiked),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Icon(
                    _isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: _isLiked ? AppColors.accent : Colors.white,
                    size: 24,
                  ),
                ),
              ),
              if (widget.tracks.isNotEmpty) ...[
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () => context.playAndOpenPlayer(
                    ref,
                    widget.tracks.first,
                    queue: widget.tracks,
                  ),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: AppGradients.orange,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.5),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FallbackCover extends StatelessWidget {
  final String initial;
  const _FallbackCover({required this.initial});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.accent.withValues(alpha: 0.45), AppColors.surface],
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: 84,
            fontWeight: FontWeight.w800,
            color: Colors.white.withValues(alpha: 0.25),
          ),
        ),
      ),
    );
  }
}

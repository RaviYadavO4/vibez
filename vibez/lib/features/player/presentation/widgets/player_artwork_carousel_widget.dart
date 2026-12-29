import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:vibez/core/core_app.dart';

class PlayerArtworkCarouselWidget extends ConsumerWidget {
  final PageController pageController;
  final Track fallbackTrack;
  final Color glowColor;
  final ValueChanged<int> onUserSwipe;

  const PlayerArtworkCarouselWidget({
    super.key,
    required this.pageController,
    required this.fallbackTrack,
    required this.glowColor,
    required this.onUserSwipe,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(audioEngineProvider);
    final queue = engine.queue.isNotEmpty ? engine.queue : [fallbackTrack];
    final cardSize = context.screenWidth * 0.82;

    return SizedBox(
      height: context.screenWidth * 0.86,
      child: PageView.builder(
        controller: pageController,
        physics: const BouncingScrollPhysics(),
        itemCount: queue.length,
        onPageChanged: (index) {
          onUserSwipe(index);
          if (index != engine.currentIndex && index < queue.length) {
            HapticFeedback.lightImpact();
            engine.playTrack(queue[index], contextQueue: queue);
          }
        },
        itemBuilder: (_, index) {
          final item = queue[index];
          final isCurrent = index == engine.currentIndex;

          return AnimatedBuilder(
            animation: pageController,
            builder: (context, child) {
              double offset = 0.0;
              if (pageController.position.haveDimensions) {
                offset =
                    (pageController.page ?? index.toDouble()) -
                    index.toDouble();
              }
              final clamped = offset.clamp(-1.0, 1.0);
              final isLeaving = clamped > 0;
              final angle = clamped * (math.pi / 2.2);
              final scale = 1.0 - (clamped.abs() * 0.08);

              final matrix = Matrix4.identity()
                ..setEntry(3, 2, 0.0018)
                ..rotateY(angle)
                ..scale(scale, scale, 1.0);

              return Transform(
                transform: matrix,
                alignment: isLeaving
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Opacity(
                  opacity: (1.0 - (clamped.abs() * 0.35)).clamp(0.45, 1.0),
                  child: child,
                ),
              );
            },
            child: Center(
              child: Hero(
                tag: isCurrent
                    ? 'track_art_${item.id}'
                    : 'carousel_art_${item.id}_$index',
                child: Container(
                  width: cardSize,
                  height: cardSize,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                      width: 1,
                    ),
                    boxShadow: [
                      if (isCurrent)
                        BoxShadow(
                          color: glowColor.withValues(alpha: 0.45),
                          blurRadius: 34,
                          offset: const Offset(0, 14),
                        ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.6),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: TrackArtworkWidget(
                    track: item,
                    size: cardSize,
                    borderRadius: 28,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:vibez/core/core_app.dart';

import 'widgets/player_widgets.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  final Track track;
  final bool loadFromStream;
  final List<Track>? queueContext;

  const PlayerScreen({
    super.key,
    required this.track,
    this.loadFromStream = true,
    this.queueContext,
  });

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  Color _glowColor = AppColors.glowOrange;
  String? _lastExtractedId;
  late PageController _pageController;
  int? _userSwipedToIndex;
  double _dragY = 0.0;

  @override
  void initState() {
    super.initState();
    final engine = ref.read(audioEngineProvider);
    final initialIdx = _resolveInitialIndex(engine);
    _pageController = PageController(
      initialPage: initialIdx,
      viewportFraction: 1.0,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _initTrack());
  }

  int _resolveInitialIndex(VibezAudioEngine engine) {
    if (!widget.loadFromStream && engine.currentIndex >= 0) {
      return engine.currentIndex;
    }
    if (widget.queueContext != null && widget.queueContext!.isNotEmpty) {
      final idx = widget.queueContext!.indexWhere(
        (t) => t.id == widget.track.id,
      );
      if (idx >= 0) return idx;
    }
    return 0;
  }

  Future<void> _initTrack() async {
    _extractColor(widget.track);
    if (widget.loadFromStream) {
      await ref
          .read(audioEngineProvider)
          .playTrack(widget.track, contextQueue: widget.queueContext);
      ref.read(recentlyPlayedProvider.notifier).addTrack(widget.track);
      ref.read(statsProvider.notifier).recordPlay(widget.track);
    }
  }

  Future<void> _extractColor(Track track) async {
    if (_lastExtractedId == track.id) return;
    _lastExtractedId = track.id;
    if (track.artworkUrl.isEmpty) return;
    try {
      final palette = await PaletteGenerator.fromImageProvider(
        NetworkImage(track.artworkUrl),
        maximumColorCount: 6,
        size: const Size(80, 80),
      );
      if (mounted) {
        setState(() {
          _glowColor =
              palette.vibrantColor?.color ??
              palette.dominantColor?.color ??
              AppColors.glowOrange;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(audioEngineProvider);
    final track = engine.currentTrack ?? widget.track;

    _extractColor(track);

    final targetIdx = engine.currentIndex;
    if (_pageController.hasClients && targetIdx >= 0) {
      if (_userSwipedToIndex == targetIdx) {
        _userSwipedToIndex = null;
      } else if (_userSwipedToIndex == null &&
          _pageController.page?.round() != targetIdx) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_pageController.hasClients) {
            _pageController.animateToPage(
              targetIdx,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
            );
          }
        });
      }
    }

    final dragProgress = (_dragY / context.screenHeight).clamp(0.0, 1.0);
    final scale = 1.0 - (dragProgress * 0.08);
    final cornerRadius = dragProgress * 36.0;

    return GestureDetector(
      onVerticalDragUpdate: (d) {
        setState(() {
          _dragY = (_dragY + d.delta.dy).clamp(0.0, context.screenHeight);
        });
      },
      onVerticalDragEnd: (d) {
        final velocity = d.primaryVelocity ?? 0;
        if (_dragY > 130 || velocity > 550) {
          HapticFeedback.lightImpact();
          context.pop();
        } else {
          setState(() => _dragY = 0.0);
        }
      },
      onVerticalDragCancel: () => setState(() => _dragY = 0.0),
      child: AnimatedContainer(
        duration: Duration(milliseconds: _dragY == 0 ? 240 : 0),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()
          ..translate(0.0, _dragY)
          ..scale(scale, scale, 1.0),
        transformAlignment: Alignment.topCenter,
        child: ClipRRect(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(cornerRadius),
          ),
          child: ColoredBox(
            color: AppColors.background,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 650),
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.55),
                  radius: 1.25,
                  colors: [
                    _glowColor.withValues(alpha: 0.58),
                    _glowColor.withValues(alpha: 0.16),
                    AppColors.background,
                  ],
                  stops: const [0.0, 0.48, 1.0],
                ),
              ),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                appBar: PlayerAppBarWidget(
                  glowColor: _glowColor,
                  activeTrack: track,
                ),
                body: SafeArea(
                  child: Column(
                    children: [
                      const Spacer(),
                      PlayerArtworkCarouselWidget(
                        pageController: _pageController,
                        fallbackTrack: track,
                        glowColor: _glowColor,
                        onUserSwipe: (idx) => _userSwipedToIndex = idx,
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                        child: Column(
                          children: [
                            PlayerTrackInfoWidget(track: track),
                            const SizedBox(height: 16),
                            PlayerSeekBarWidget(track: track),
                            const SizedBox(height: 18),
                            const PlayerControlDockWidget(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

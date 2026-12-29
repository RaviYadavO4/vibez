import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:vibez/core/core_app.dart';

import 'shell_widgets.dart';

class VibezMiniPlayer extends ConsumerStatefulWidget {
  const VibezMiniPlayer({super.key});

  @override
  ConsumerState<VibezMiniPlayer> createState() => _VibezMiniPlayerState();
}

class _VibezMiniPlayerState extends ConsumerState<VibezMiniPlayer> {
  Color _tintColor = AppColors.accent;
  String? _lastTrackId;
  double _innerDragOffset = 0.0;
  int _slideDirection = 1;

  Future<void> _updateTintColor(Track track) async {
    if (_lastTrackId == track.id) return;
    _lastTrackId = track.id;

    if (track.artworkUrl.isEmpty) {
      if (mounted) setState(() => _tintColor = AppColors.accent);
      return;
    }

    try {
      final palette = await PaletteGenerator.fromImageProvider(
        NetworkImage(track.artworkUrl),
        maximumColorCount: 6,
        size: const Size(64, 64),
      );
      if (mounted) {
        setState(() {
          _tintColor =
              palette.vibrantColor?.color ??
              palette.dominantColor?.color ??
              AppColors.accent;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _tintColor = AppColors.accent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final manager = ref.watch(audioEngineProvider);
    final track = manager.currentTrack;
    final visible = track != null;

    if (track != null) _updateTintColor(track);

    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0, 1.8),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 240),
        child: track == null
            ? const SizedBox.shrink()
            : GestureDetector(
                onTap: () => context.push(
                  AppRoutes.player,
                  extra: PlayerRouteArgs(track: track, loadFromStream: false),
                ),
                onHorizontalDragUpdate: (d) => setState(() {
                  _innerDragOffset = (_innerDragOffset + d.delta.dx).clamp(
                    -75.0,
                    75.0,
                  );
                }),
                onHorizontalDragEnd: (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (_innerDragOffset < -30 || v < -250) {
                    HapticFeedback.lightImpact();
                    _slideDirection = 1;
                    manager.next();
                  } else if (_innerDragOffset > 30 || v > 250) {
                    HapticFeedback.lightImpact();
                    _slideDirection = -1;
                    manager.previous();
                  }
                  setState(() => _innerDragOffset = 0.0);
                },
                onHorizontalDragCancel: () =>
                    setState(() => _innerDragOffset = 0.0),
                child: Container(
                  height: 58,
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.pillBorder,
                    boxShadow: [
                      BoxShadow(
                        color: _tintColor.withValues(alpha: 0.25),
                        blurRadius: 22,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.65),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadius.pillBorder,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        padding: const EdgeInsets.fromLTRB(7, 0, 9, 0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              _tintColor.withValues(alpha: 0.28),
                              const Color(0xFF141110).withValues(alpha: 0.88),
                            ],
                          ),
                          borderRadius: AppRadius.pillBorder,
                          border: Border.all(
                            color: _tintColor.withValues(alpha: 0.35),
                            width: 1,
                          ),
                        ),
                        child: MiniContentRowWidget(
                          track: track,
                          dragOffset: _innerDragOffset,
                          slideDirection: _slideDirection,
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

import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:audio_engine/audio_engine.dart';

import '../../../../providers/vibez_state_providers.dart';

class PlayerAudioSheets {
  static void showQueue(BuildContext context, VibezAudioEngine engine) {
    final queue = engine.queue;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'UP NEXT IN QUEUE',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.45,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: queue.length,
                  itemBuilder: (_, idx) {
                    final item = queue[idx];
                    final isCurrent = idx == engine.currentIndex;
                    return InkWell(
                      onTap: () {
                        Navigator.pop(ctx);
                        engine.playTrack(item, contextQueue: queue);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                item.artworkUrl,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    TrackTileWidgets.fallbackArt(size: 44),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: isCurrent
                                          ? AppColors.accent
                                          : AppColors.ink,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    item.artist,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.muted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (isCurrent)
                              const Icon(
                                Icons.graphic_eq_rounded,
                                color: AppColors.accent,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showOptions(
    BuildContext context,
    VibezAudioEngine engine,
    Track activeTrack,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.lyrics_outlined,
                  color: AppColors.accent,
                ),
                title: const Text(
                  'Synced Lyrics',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  showLyrics(context, activeTrack);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.equalizer_rounded,
                  color: AppColors.accent,
                ),
                title: const Text(
                  'Equalizer & Bass Boost',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  showEqualizer(context, engine);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.speed_rounded,
                  color: AppColors.accent,
                ),
                title: const Text(
                  'Speed, Slowed & Crossfade',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  showSpeedAndCrossfade(context, engine);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.playlist_add_rounded,
                  color: AppColors.accent,
                ),
                title: const Text(
                  'Add to Playlist',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  showAddToPlaylist(context, activeTrack);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.timer_outlined,
                  color: AppColors.accent,
                ),
                title: const Text(
                  'Sleep Timer',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  showSleepTimer(context, engine);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showLyrics(BuildContext context, Track track) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          final engine = ref.watch(audioEngineProvider);
          final lyricsAsync = ref.watch(
            syncedLyricsProvider((title: track.title, artist: track.artist)),
          );
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
              child: Column(
                children: [
                  Text(
                    'LYRICS • ${track.title.toUpperCase()}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: lyricsAsync.when(
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                        ),
                      ),
                      error: (_, __) => const Center(
                        child: AnimatedEmptyTracks(
                          title: 'Lyrics Unavailable',
                          subtitle: 'Could not load synced lyrics',
                        ),
                      ),
                      data: (lines) {
                        if (lines.isEmpty) {
                          return const Center(
                            child: AnimatedEmptyTracks(
                              icon: Icons.lyrics_outlined,
                              title: 'No Synced Lyrics',
                              subtitle: 'No lyrics found for this track',
                            ),
                          );
                        }
                        return StreamBuilder<Duration>(
                          stream: engine.player.positionStream,
                          builder: (_, snap) {
                            final pos = snap.data ?? Duration.zero;
                            int active = 0;
                            for (int i = 0; i < lines.length; i++) {
                              if (lines[i].timestamp <= pos) active = i;
                            }
                            return ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: lines.length,
                              itemBuilder: (_, i) {
                                final isCur =
                                    i == active &&
                                    lines[i].timestamp > Duration.zero;
                                return GestureDetector(
                                  onTap: () {
                                    if (lines[i].timestamp > Duration.zero) {
                                      engine.player.seek(lines[i].timestamp);
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      lines[i].text,
                                      style: TextStyle(
                                        fontSize: isCur ? 20 : 15.5,
                                        fontWeight: isCur
                                            ? FontWeight.w800
                                            : FontWeight.w500,
                                        color: isCur
                                            ? AppColors.accent
                                            : Colors.white54,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static void showEqualizer(BuildContext context, VibezAudioEngine engine) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => FutureBuilder<AndroidEqualizerParameters>(
        future: () async {
          await engine.equalizer.setEnabled(true);
          return engine.equalizer.parameters;
        }(),
        builder: (_, snap) {
          final params = snap.data;
          return Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '5-BAND EQUALIZER',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 16),
                if (params == null)
                  const CircularProgressIndicator(color: AppColors.accent)
                else
                  SizedBox(
                    height: 180,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: params.bands.map((band) {
                        return StreamBuilder<double>(
                          stream: band.gainStream,
                          builder: (_, gSnap) => Column(
                            children: [
                              Expanded(
                                child: RotatedBox(
                                  quarterTurns: 3,
                                  child: Slider(
                                    value: (gSnap.data ?? band.gain).clamp(
                                      params.minDecibels,
                                      params.maxDecibels,
                                    ),
                                    min: params.minDecibels,
                                    max: params.maxDecibels,
                                    activeColor: AppColors.accent,
                                    onChanged: band.setGain,
                                  ),
                                ),
                              ),
                              Text(
                                '${(band.centerFrequency / 1000).round()}Hz',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  static void showSpeedAndCrossfade(
    BuildContext context,
    VibezAudioEngine engine,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SPEED, VIBE & CROSSFADE',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _modeBtn(ctx, 'Slowed 🌙', () async {
                      await engine.setSpeedAndPitch(0.82, 0.88);
                      setSheetState(() {});
                    }),
                    _modeBtn(ctx, 'Normal', () async {
                      await engine.setSpeedAndPitch(1.0, 1.0);
                      setSheetState(() {});
                    }),
                    _modeBtn(ctx, 'Sped Up ⚡', () async {
                      await engine.setSpeedAndPitch(1.22, 1.12);
                      setSheetState(() {});
                    }),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Speed: ${engine.playbackSpeed.toStringAsFixed(2)}x',
                  style: const TextStyle(fontSize: 13, color: AppColors.ink),
                ),
                Slider(
                  value: engine.playbackSpeed.clamp(0.5, 1.75),
                  min: 0.5,
                  max: 1.75,
                  activeColor: AppColors.accent,
                  onChanged: (val) async {
                    await engine.setSpeedAndPitch(val, engine.playbackPitch);
                    setSheetState(() {});
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'CROSSFADE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [0, 3, 5, 8].map((sec) {
                    final active = engine.crossfadeSeconds == sec;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        engine.setCrossfadeSeconds(sec);
                        setSheetState(() {});
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: active
                            ? ctx.accentGlowBox()
                            : ctx.glassBox(radius: AppRadius.pill),
                        child: Text(
                          sec == 0 ? 'Off' : '${sec}s',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : AppColors.ink,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget _modeBtn(BuildContext ctx, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: ctx.glassBox(radius: AppRadius.pill),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }

  static void showSleepTimer(BuildContext context, VibezAudioEngine engine) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SLEEP TIMER',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [15, 30, 45, 60].map((min) {
                return GestureDetector(
                  onTap: () {
                    engine.startSleepTimer(Duration(minutes: min));
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: ctx.glassBox(radius: AppRadius.pill),
                    child: Text(
                      '${min}m',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (engine.hasSleepTimer) ...[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  engine.cancelSleepTimer();
                  Navigator.pop(ctx);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: ctx.accentGlowBox(),
                  child: const Center(
                    child: Text(
                      'CANCEL TIMER',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static void showAddToPlaylist(BuildContext context, Track activeTrack) {
    final nameController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (_) => Consumer(
        builder: (ctx, ref, _) {
          final playlists = ref.watch(userPlaylistsProvider);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              18,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ADD TO PLAYLIST',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: ctx.glassBox(radius: AppRadius.pill),
                        child: TextField(
                          controller: nameController,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 13.5,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Create new playlist...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 11,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () async {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;
                        await ref
                            .read(userPlaylistsProvider.notifier)
                            .createPlaylist(name);
                        final created = ref.read(userPlaylistsProvider).last;
                        await ref
                            .read(userPlaylistsProvider.notifier)
                            .toggleTrack(created.id, activeTrack);
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        decoration: ctx.accentGlowBox(),
                        child: const Text(
                          'Create',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...playlists.map((pl) {
                  final added = pl.tracks.any((t) => t.id == activeTrack.id);
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.queue_music_rounded,
                      color: AppColors.accent,
                    ),
                    title: Text(
                      pl.name,
                      style: const TextStyle(color: AppColors.ink),
                    ),
                    trailing: Icon(
                      added
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                      color: added ? AppColors.accent : AppColors.muted,
                    ),
                    onTap: () => ref
                        .read(userPlaylistsProvider.notifier)
                        .toggleTrack(pl.id, activeTrack),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

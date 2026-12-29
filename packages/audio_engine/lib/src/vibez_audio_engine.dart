import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:domain/domain.dart';
import 'package:data/data.dart';

enum RepeatMode { off, all, one }

class VibezAudioEngine extends ChangeNotifier {
  final AudioDiskCache _diskCache;

  final AndroidEqualizer equalizer = AndroidEqualizer();
  late final AudioPlayer player = AudioPlayer(
    audioPipeline: AudioPipeline(androidAudioEffects: [equalizer]),
  );

  VibezAudioEngine(this._diskCache) {
    player.currentIndexStream.listen((index) {
      if (index != null && index >= 0 && index < _queue.length) {
        if (_currentIndex != index) {
          _currentIndex = index;
          _diskCache.cacheTrack(_queue[_currentIndex]);
          notifyListeners();
        }
      }
    });

    player.playerStateStream.listen((state) {
      if (state.playing && _isLoadingTrack) {
        _isLoadingTrack = false;
        notifyListeners();
      }
      if (state.processingState == ProcessingState.completed) {
        if (_repeat == RepeatMode.one) {
          player.seek(Duration.zero);
          player.play();
        } else if (player.hasNext) {
          player.seekToNext();
        }
      }
    });

    player.positionStream.listen((pos) {
      if (_crossfadeSeconds <= 0 || _isCrossfading || !player.playing) return;
      final total = player.duration;
      if (total == null || total.inSeconds <= _crossfadeSeconds + 2) return;

      final remaining = total - pos;
      if (remaining.inMilliseconds > 0 &&
          remaining.inSeconds <= _crossfadeSeconds &&
          player.hasNext) {
        _triggerCrossfadeToNext();
      }
    });
  }

  List<Track> _queue = [];
  int _currentIndex = -1;
  bool _shuffle = false;
  RepeatMode _repeat = RepeatMode.off;
  bool _isLoadingTrack = false;
  String? _error;

  double _playbackSpeed = 1.0;
  double _playbackPitch = 1.0;
  int _crossfadeSeconds = 0;
  bool _isCrossfading = false;

  List<Track> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  bool get shuffle => _shuffle;
  RepeatMode get repeat => _repeat;
  bool get isLoadingTrack => _isLoadingTrack;
  String? get error => _error;
  double get playbackSpeed => _playbackSpeed;
  double get playbackPitch => _playbackPitch;
  int get crossfadeSeconds => _crossfadeSeconds;

  Track? get currentTrack =>
      (_currentIndex >= 0 && _currentIndex < _queue.length)
      ? _queue[_currentIndex]
      : null;

  DateTime? _sleepDeadline;
  Timer? _sleepTimer;
  bool _isFading = false;

  bool get hasSleepTimer => _sleepDeadline != null;
  Duration? get sleepRemaining {
    if (_sleepDeadline == null) return null;
    final rem = _sleepDeadline!.difference(DateTime.now());
    return rem.isNegative ? Duration.zero : rem;
  }

  Future<AudioSource> _buildSource(Track track) async {
    final tag = MediaItem(
      id: track.id,
      album: 'VIBEZ',
      title: track.title,
      artist: track.artist,
      duration: Duration(seconds: track.duration),
      artUri: track.artworkUrl.isNotEmpty ? Uri.parse(track.artworkUrl) : null,
    );

    if (track.streamUrl.startsWith('/') ||
        track.streamUrl.startsWith('file://')) {
      final path = track.streamUrl.replaceFirst('file://', '');
      return AudioSource.file(path, tag: tag);
    }

    final cachedPath = await _diskCache.getCachedFilePath(track.id);
    if (cachedPath != null) {
      return AudioSource.file(cachedPath, tag: tag);
    }

    return AudioSource.uri(Uri.parse(track.streamUrl), tag: tag);
  }

  Future<void> playTrack(Track track, {List<Track>? contextQueue}) async {
    final newQueue = (contextQueue != null && contextQueue.isNotEmpty)
        ? List<Track>.from(contextQueue)
        : [track];

    int targetIndex = newQueue.indexWhere((t) => t.id == track.id);
    if (targetIndex < 0) {
      newQueue.insert(0, track);
      targetIndex = 0;
    }

    final isSameQueue =
        _queue.length == newQueue.length &&
        _queue.isNotEmpty &&
        _queue.first.id == newQueue.first.id &&
        _queue.last.id == newQueue.last.id;

    if (isSameQueue && player.audioSource != null && _error == null) {
      _currentIndex = targetIndex;
      _isLoadingTrack = false;
      notifyListeners();
      if (player.currentIndex != targetIndex) {
        await player.seek(Duration.zero, index: targetIndex);
      }
      if (!player.playing) await player.play();
      _diskCache.cacheTrack(_queue[_currentIndex]);
      return;
    }

    _queue = newQueue;
    _currentIndex = targetIndex;
    _isLoadingTrack = true;
    _error = null;
    notifyListeners();

    try {
      final sources = await Future.wait(_queue.map(_buildSource));
      await player.setAudioSource(
        ConcatenatingAudioSource(children: sources),
        initialIndex: _currentIndex,
      );
      _isLoadingTrack = false;
      notifyListeners();
      await player.play();
      _diskCache.cacheTrack(_queue[_currentIndex]);
    } on PlayerInterruptedException {
      _isLoadingTrack = false;
      notifyListeners();
    } catch (_) {
      _isLoadingTrack = false;
      _error = 'Playback failed';
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (_error != null && currentTrack != null) {
      await playTrack(currentTrack!, contextQueue: _queue);
      return;
    }
    player.playing ? await player.pause() : await player.play();
  }

  Future<void> next() async {
    if (_queue.isEmpty) return;
    if (player.hasNext) {
      await player.seekToNext();
    } else if (_repeat == RepeatMode.all) {
      await player.seek(Duration.zero, index: 0);
    }
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    if (player.position.inSeconds > 3) {
      await player.seek(Duration.zero);
      return;
    }
    if (player.hasPrevious) {
      await player.seekToPrevious();
    } else {
      await player.seek(Duration.zero);
    }
  }

  Future<void> toggleShuffle() async {
    _shuffle = !_shuffle;
    await player.setShuffleModeEnabled(_shuffle);
    notifyListeners();
  }

  Future<void> cycleRepeat() async {
    _repeat = RepeatMode.values[(_repeat.index + 1) % RepeatMode.values.length];
    final loop = _repeat == RepeatMode.all
        ? LoopMode.all
        : (_repeat == RepeatMode.one ? LoopMode.one : LoopMode.off);
    await player.setLoopMode(loop);
    notifyListeners();
  }

  Future<void> setSpeedAndPitch(double speed, double pitch) async {
    _playbackSpeed = speed;
    _playbackPitch = pitch;
    await player.setSpeed(speed);
    await player.setPitch(pitch);
    notifyListeners();
  }

  void setCrossfadeSeconds(int seconds) {
    _crossfadeSeconds = seconds;
    notifyListeners();
  }

  Future<void> _triggerCrossfadeToNext() async {
    _isCrossfading = true;
    const steps = 15;
    final delay = Duration(milliseconds: (_crossfadeSeconds * 500) ~/ steps);
    for (int i = steps; i >= 1; i--) {
      if (!player.playing) break;
      await player.setVolume((i / steps).clamp(0.1, 1.0));
      await Future.delayed(delay);
    }
    if (player.hasNext) await player.seekToNext();
    for (int i = 1; i <= steps; i++) {
      await player.setVolume((i / steps).clamp(0.1, 1.0));
      await Future.delayed(delay);
    }
    await player.setVolume(1.0);
    _isCrossfading = false;
  }

  void startSleepTimer(Duration duration) {
    cancelSleepTimer();
    _sleepDeadline = DateTime.now().add(duration);
    notifyListeners();
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_sleepDeadline == null) return;
      final rem = _sleepDeadline!.difference(DateTime.now());
      if (rem <= Duration.zero) {
        player.pause();
        cancelSleepTimer();
      } else if (rem <= const Duration(seconds: 30) && !_isFading) {
        _isFading = true;
        player.setVolume((rem.inSeconds / 30).clamp(0.05, 1.0));
      }
      notifyListeners();
    });
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _sleepDeadline = null;
    _isFading = false;
    player.setVolume(1.0);
    notifyListeners();
  }

  @override
  Future<void> dispose() async {
    cancelSleepTimer();
    await player.dispose();
    super.dispose();
  }
}

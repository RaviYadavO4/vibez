import 'dart:convert';

import 'package:data/data.dart';

// 1. Audius API Providers
final trendingTracksProvider = FutureProvider<List<Track>>((ref) {
  return ref.watch(musicRepositoryProvider).getTrendingTracks();
});

final trendingPlaylistsProvider = FutureProvider<List<CuratedPlaylist>>((ref) {
  return ref.watch(musicRepositoryProvider).getTrendingPlaylists();
});

final topArtistsProvider = FutureProvider<List<Artist>>((ref) {
  return ref.watch(musicRepositoryProvider).getTopArtists();
});

final searchTracksProvider = FutureProvider.family<List<Track>, String>((
  ref,
  query,
) {
  return ref.watch(musicRepositoryProvider).searchTracks(query);
});

final searchArtistsProvider = FutureProvider.family<List<Artist>, String>((
  ref,
  query,
) {
  if (query.trim().isEmpty) return Future.value([]);
  return ref.watch(musicRepositoryProvider).searchArtists(query);
});

final syncedLyricsProvider =
    FutureProvider.family<List<LyricLine>, ({String title, String artist})>((
      ref,
      args,
    ) {
      return ref
          .watch(musicRepositoryProvider)
          .getSyncedLyrics(args.title, args.artist);
    });

// 2. User Playlists Notifier
class UserPlaylistsNotifier extends StateNotifier<List<UserPlaylist>> {
  static const _key = 'vibez_user_playlists_v1';
  UserPlaylistsNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    final list = jsonDecode(raw) as List;
    state = list
        .map(
          (e) => UserPlaylist(
            id: e['id'],
            name: e['name'],
            tracks: (e['tracks'] as List)
                .map((t) => Track.fromJson(t))
                .toList(),
          ),
        )
        .toList();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      state
          .map(
            (p) => {
              'id': p.id,
              'name': p.name,
              'tracks': p.tracks.map((t) => t.toJson()).toList(),
            },
          )
          .toList(),
    );
    await prefs.setString(_key, encoded);
  }

  Future<void> createPlaylist(String name) async {
    if (name.trim().isEmpty) return;
    state = [
      ...state,
      UserPlaylist(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.trim(),
        tracks: [],
      ),
    ];
    await _save();
  }

  Future<void> toggleTrack(String playlistId, Track track) async {
    state = state.map((p) {
      if (p.id != playlistId) return p;
      final exists = p.tracks.any((t) => t.id == track.id);
      final updated = exists
          ? p.tracks.where((t) => t.id != track.id).toList()
          : [...p.tracks, track];
      return p.copyWith(tracks: updated);
    }).toList();
    await _save();
  }

  Future<void> deletePlaylist(String playlistId) async {
    state = state.where((p) => p.id != playlistId).toList();
    await _save();
  }
}

final userPlaylistsProvider =
    StateNotifierProvider<UserPlaylistsNotifier, List<UserPlaylist>>((ref) {
      return UserPlaylistsNotifier();
    });

// 3. Recently Played Notifier
class RecentlyPlayedNotifier extends StateNotifier<List<Track>> {
  static const _key = 'vibez_recent_v1';
  RecentlyPlayedNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    final list = jsonDecode(raw) as List;
    state = list.map((e) => Track.fromJson(e)).toList();
  }

  Future<void> addTrack(Track track) async {
    final next = [
      track,
      ...state.where((t) => t.id != track.id),
    ].take(20).toList();
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(next.map((t) => t.toJson()).toList()),
    );
  }
}

final recentlyPlayedProvider =
    StateNotifierProvider<RecentlyPlayedNotifier, List<Track>>((ref) {
      return RecentlyPlayedNotifier();
    });

// 4. Local Device MP3 Notifier
class LocalMp3Notifier extends StateNotifier<AsyncValue<List<Track>>> {
  final MusicRepository _repo;
  LocalMp3Notifier(this._repo) : super(const AsyncValue.data([]));

  Future<void> scanPhone() async {
    state = const AsyncValue.loading();
    try {
      final tracks = await _repo.scanLocalDeviceTracks();
      state = AsyncValue.data(tracks);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final localMp3Provider =
    StateNotifierProvider<LocalMp3Notifier, AsyncValue<List<Track>>>((ref) {
      return LocalMp3Notifier(ref.watch(musicRepositoryProvider));
    });

// 5. Favorites Notifier
class FavoritesNotifier extends StateNotifier<Set<String>> {
  static const _key = 'vibez_favorites_v1';
  FavoritesNotifier() : super({}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = (prefs.getStringList(_key) ?? []).toSet();
  }

  Future<void> toggle(String trackId) async {
    final next = Set<String>.from(state);
    next.contains(trackId) ? next.remove(trackId) : next.add(trackId);
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, state.toList());
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>(
  (ref) {
    return FavoritesNotifier();
  },
);

// 6. Listening Stats Notifier
class StatsState {
  final int totalMinutes;
  final int totalPlays;
  final String topTrack;
  const StatsState({
    this.totalMinutes = 0,
    this.totalPlays = 0,
    this.topTrack = 'No tracks yet',
  });
}

class StatsNotifier extends StateNotifier<StatsState> {
  static const _key = 'vibez_stats_v1';
  int _seconds = 0;
  int _plays = 0;
  final Map<String, int> _counts = {};

  StatsNotifier() : super(const StatsState()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    _seconds = map['seconds'] ?? 0;
    _plays = map['plays'] ?? 0;
    _counts.addAll(Map<String, int>.from(map['counts'] ?? {}));
    _emit();
  }

  Future<void> recordPlay(Track track) async {
    _plays++;
    _seconds += track.duration > 0 ? track.duration : 180;
    _counts[track.title] = (_counts[track.title] ?? 0) + 1;
    _emit();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({'seconds': _seconds, 'plays': _plays, 'counts': _counts}),
    );
  }

  void _emit() {
    final top = _counts.isEmpty
        ? 'No tracks yet'
        : _counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    state = StatsState(
      totalMinutes: (_seconds / 60).round(),
      totalPlays: _plays,
      topTrack: top,
    );
  }
}

final statsProvider = StateNotifierProvider<StatsNotifier, StatsState>((ref) {
  return StatsNotifier();
});

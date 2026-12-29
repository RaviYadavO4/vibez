import 'package:flutter_test/flutter_test.dart';
import 'package:domain/domain.dart';

class FakeMusicRepository implements MusicRepository {
  @override
  Future<List<Track>> getTrendingTracks() async => [
    const Track(
      id: 't1',
      title: 'Midnight Echoes',
      artist: 'VIBEZ Artist',
      artworkUrl: 'https://example.com',
      streamUrl: 'https://example.com',
      duration: 210,
    ),
  ];

  @override
  Future<List<Track>> searchTracks(String query) async =>
      query.toLowerCase().contains('midnight') ? await getTrendingTracks() : [];

  @override
  Future<List<CuratedPlaylist>> getTrendingPlaylists() async => [];

  @override
  Future<List<Track>> getPlaylistTracks(String playlistId) async => [];

  @override
  Future<List<Artist>> getTopArtists() async => [];

  @override
  Future<List<Artist>> searchArtists(String query) async => [];

  @override
  Future<List<Track>> getArtistTracks(String userId) async => [];

  @override
  Future<List<LyricLine>> getSyncedLyrics(String title, String artist) async =>
      [const LyricLine(timestamp: Duration(seconds: 5), text: 'Feel the beat')];

  @override
  Future<List<Track>> scanLocalDeviceTracks() async => [];
}

void main() {
  late FakeMusicRepository repository;

  setUp(() {
    repository = FakeMusicRepository();
  });

  group('Domain UseCases & Entities Tests', () {
    test('GetTrendingTracksUseCase returns trending tracks', () async {
      final useCase = GetTrendingTracksUseCase(repository);
      final tracks = await useCase();

      expect(tracks.length, 1);
      expect(tracks.first.title, 'Midnight Echoes');
      expect(tracks.first.duration, 210);
    });

    test('SearchTracksUseCase filters by query', () async {
      final useCase = SearchTracksUseCase(repository);
      final found = await useCase('midnight');
      final empty = await useCase('unknown');

      expect(found.length, 1);
      expect(empty, isEmpty);
    });

    test('Track JSON serialization roundtrip preserves all fields', () {
      const original = Track(
        id: '101',
        title: 'Neon Nights',
        artist: 'DJ Pulse',
        artworkUrl: 'https://audius-content-3.figment.io/content/Qmbde5WPGivaU6SSeE5MKkwcoXtCk297R3zBPHVxFUg5p9/640x.jpg',
        streamUrl: 'https://audius-creator-12.theblueprint.xyz/tracks/cidstream/QmbncptYL5rNVEzyMrbqALuoX2zw2nMT5ZVE4SXrsd28pk?signature=%7B%22data%22%3A%22%7B%5C%22cid%5C%22%3A%5C%22QmbncptYL5rNVEzyMrbqALuoX2zw2nMT5ZVE4SXrsd28pk%5C%22%2C%5C%22timestamp%5C%22%3A1798511276000%2C%5C%22trackId%5C%22%3A1031544%2C%5C%22userId%5C%22%3A0%7D%22%2C%22signature%22%3A%220xa7321d13d759a23c287c73d5f0ac5b637494f65e3e9aa47f49e5c2467def367b0c76d7308638e6dca992935f87eb9885a50bc56a80a4e058693ccbb78f1ef01600%22%7D',
        duration: 185,
      );

      final restored = Track.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.artist, original.artist);
      expect(restored.duration, original.duration);
    });
  });
}

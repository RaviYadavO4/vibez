import 'dart:convert';

import 'package:core/core.dart';
import 'package:domain/domain.dart';

class RemoteMusicDataSource {
  final Dio _dio;
  RemoteMusicDataSource(this._dio);

  static const String baseUrl = 'https://api.audius.co/v1';
  static const String appName = 'VIBEZ';

  String streamUrl(String trackId) =>
      '$baseUrl/tracks/$trackId/stream?app_name=$appName';

  Future<List<Track>> getTrendingTracks({int limit = 25}) async {
    try {
      final res = await _dio.get(
        '$baseUrl/tracks/trending',
        queryParameters: {'app_name': appName, 'limit': limit},
      );
      final map = res.data is String ? jsonDecode(res.data) : res.data;
      final List data = map?['data'] ?? [];
      return data.map((e) => _trackFromAudius(e)).toList();
    } on DioException catch (e) {
      throw NetworkFailure(e.message ?? 'Failed to load trending tracks');
    }
  }

  Future<List<Track>> searchTracks(String query, {int limit = 25}) async {
    if (query.trim().isEmpty) return [];
    try {
      final res = await _dio.get(
        '$baseUrl/tracks/search',
        queryParameters: {'app_name': appName, 'query': query, 'limit': limit},
      );
      final map = res.data is String ? jsonDecode(res.data) : res.data;
      final List data = map?['data'] ?? [];
      return data.map((e) => _trackFromAudius(e)).toList();
    } on DioException catch (e) {
      throw NetworkFailure(e.message ?? 'Search failed');
    }
  }

  Future<List<CuratedPlaylist>> getTrendingPlaylists({int limit = 12}) async {
    try {
      final res = await _dio.get(
        '$baseUrl/playlists/trending',
        queryParameters: {'app_name': appName, 'limit': limit},
      );
      final map = res.data is String ? jsonDecode(res.data) : res.data;
      final List data = map?['data'] ?? [];

      return data.map((e) {
        final artwork = e['artwork'] as Map<String, dynamic>?;
        final user = e['user'] as Map<String, dynamic>?;
        final rawTracks = e['tracks'] as List? ?? [];

        return CuratedPlaylist(
          id: e['id'].toString(),
          name: e['playlist_name'] ?? 'Untitled Playlist',
          coverUrl: artwork?['480x480'] ?? artwork?['150x150'] ?? '',
          description:
              (e['description'] != null &&
                  e['description'].toString().trim().isNotEmpty)
              ? e['description'].toString()
              : 'By ${user?['name'] ?? 'VIBEZ Creator'}',
          tracks: rawTracks.map((t) => _trackFromAudius(t)).toList(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Track>> getPlaylistTracks(String playlistId) async {
    try {
      final res = await _dio.get(
        '$baseUrl/playlists/$playlistId/tracks',
        queryParameters: {'app_name': appName},
      );
      final map = res.data is String ? jsonDecode(res.data) : res.data;
      final List data = map?['data'] ?? [];
      return data.map((e) => _trackFromAudius(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Artist>> searchArtists(String query, {int limit = 10}) async {
    try {
      final res = await _dio.get(
        '$baseUrl/users/search',
        queryParameters: {'app_name': appName, 'query': query, 'limit': limit},
      );
      final map = res.data is String ? jsonDecode(res.data) : res.data;
      final List data = map?['data'] ?? [];

      return data.map((e) {
        final pic = e['profile_picture'] as Map<String, dynamic>?;
        return Artist(
          id: e['id'].toString(),
          name: e['name'] ?? 'Artist',
          avatarUrl: pic?['480x480'] ?? pic?['150x150'] ?? '',
          bio: e['bio'] ?? '@${e['handle'] ?? 'creator'}',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Track>> getArtistTracks(String userId, {int limit = 20}) async {
    try {
      final res = await _dio.get(
        '$baseUrl/users/$userId/tracks',
        queryParameters: {'app_name': appName, 'limit': limit},
      );
      final map = res.data is String ? jsonDecode(res.data) : res.data;
      final List data = map?['data'] ?? [];
      return data.map((e) => _trackFromAudius(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<LyricLine>> fetchSyncedLyrics(String title, String artist) async {
    try {
      final cleanTitle = title
          .replaceAll(RegExp(r'\(.*?\)|\[.*?\]'), '')
          .trim();
      final res = await _dio.get(
        'https://lrclib.net',
        queryParameters: {'track_name': cleanTitle, 'artist_name': artist},
      );
      final data = res.data is String ? jsonDecode(res.data) : res.data;
      if (data is! Map<String, dynamic>) return [];
      final String? synced = data['syncedLyrics'];
      final String? plain = data['plainLyrics'];

      if (synced != null && synced.isNotEmpty) {
        return _parseLrc(synced);
      } else if (plain != null && plain.isNotEmpty) {
        return plain
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .map((l) => LyricLine(timestamp: Duration.zero, text: l.trim()))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Track _trackFromAudius(Map<String, dynamic> json) {
    final artwork = json['artwork'] as Map<String, dynamic>?;
    final user = json['user'] as Map<String, dynamic>?;
    final id = json['id'].toString();

    return Track(
      id: id,
      title: json['title'] ?? 'Unknown',
      artist: user?['name'] ?? 'Unknown Artist',
      artworkUrl: artwork?['480x480'] ?? artwork?['150x150'] ?? '',
      streamUrl: streamUrl(id),
      duration: json['duration'] ?? 0,
      isStreamable: json['isStreamable'] ?? true,
    );
  }

  List<LyricLine> _parseLrc(String lrc) {
    final regex = RegExp(r'\[(\d+):(\d+\.\d+)\](.*)');
    final lines = <LyricLine>[];
    for (final raw in lrc.split('\n')) {
      final match = regex.firstMatch(raw);
      if (match != null) {
        final min = int.parse(match.group(1)!);
        final sec = double.parse(match.group(2)!);
        final text = match.group(3)!.trim();
        if (text.isNotEmpty) {
          lines.add(
            LyricLine(
              timestamp: Duration(
                minutes: min,
                milliseconds: (sec * 1000).round(),
              ),
              text: text,
            ),
          );
        }
      }
    }
    return lines;
  }
}

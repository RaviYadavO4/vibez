import '../entities/track.dart';
import '../entities/artist.dart';
import '../entities/playlist.dart';
import '../entities/lyric_line.dart';

abstract class MusicRepository {
  Future<List<Track>> getTrendingTracks();
  Future<List<CuratedPlaylist>> getTrendingPlaylists();
  Future<List<Track>> getPlaylistTracks(String playlistId);
  Future<List<Artist>> getTopArtists();
  Future<List<Track>> searchTracks(String query);
  Future<List<Artist>> searchArtists(String query);
  Future<List<Track>> getArtistTracks(String userId);
  Future<List<LyricLine>> getSyncedLyrics(String title, String artist);
  Future<List<Track>> scanLocalDeviceTracks();
}

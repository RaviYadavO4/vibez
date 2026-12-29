import '../../../data.dart';

class MusicRepositoryImpl implements MusicRepository {
  final RemoteMusicDataSource remote;
  final LocalMp3DataSource localMp3;

  MusicRepositoryImpl({required this.remote, required this.localMp3});

  @override
  Future<List<Track>> getTrendingTracks() => remote.getTrendingTracks();

  @override
  Future<List<CuratedPlaylist>> getTrendingPlaylists() =>
      remote.getTrendingPlaylists();

  @override
  Future<List<Track>> getPlaylistTracks(String playlistId) =>
      remote.getPlaylistTracks(playlistId);

  @override
  Future<List<Artist>> getTopArtists() => remote.searchArtists('electronic');

  @override
  Future<List<Track>> searchTracks(String query) => remote.searchTracks(query);

  @override
  Future<List<Artist>> searchArtists(String query) =>
      remote.searchArtists(query);

  @override
  Future<List<Track>> getArtistTracks(String userId) =>
      remote.getArtistTracks(userId);

  @override
  Future<List<LyricLine>> getSyncedLyrics(String title, String artist) =>
      remote.fetchSyncedLyrics(title, artist);

  @override
  Future<List<Track>> scanLocalDeviceTracks() => localMp3.scanDeviceMp3s();
}

import '../entities/track.dart';
import '../entities/artist.dart';
import '../entities/playlist.dart';
import '../entities/lyric_line.dart';
import '../repositories/music_repository.dart';

class GetTrendingTracksUseCase {
  final MusicRepository repository;
  const GetTrendingTracksUseCase(this.repository);

  Future<List<Track>> call() => repository.getTrendingTracks();
}

class GetTrendingPlaylistsUseCase {
  final MusicRepository repository;
  const GetTrendingPlaylistsUseCase(this.repository);

  Future<List<CuratedPlaylist>> call() => repository.getTrendingPlaylists();
}

class SearchTracksUseCase {
  final MusicRepository repository;
  const SearchTracksUseCase(this.repository);

  Future<List<Track>> call(String query) => repository.searchTracks(query);
}

class SearchArtistsUseCase {
  final MusicRepository repository;
  const SearchArtistsUseCase(this.repository);

  Future<List<Artist>> call(String query) => repository.searchArtists(query);
}

class GetSyncedLyricsUseCase {
  final MusicRepository repository;
  const GetSyncedLyricsUseCase(this.repository);

  Future<List<LyricLine>> call(String title, String artist) =>
      repository.getSyncedLyrics(title, artist);
}

class ScanLocalTracksUseCase {
  final MusicRepository repository;
  const ScanLocalTracksUseCase(this.repository);

  Future<List<Track>> call() => repository.scanLocalDeviceTracks();
}

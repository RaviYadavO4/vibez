import 'track.dart';

class CuratedPlaylist {
  final String id;
  final String name;
  final String description;
  final String coverUrl;
  final List<Track> tracks;

  const CuratedPlaylist({
    required this.id,
    required this.name,
    required this.description,
    required this.coverUrl,
    this.tracks = const [],
  });
}

class UserPlaylist {
  final String id;
  final String name;
  final List<Track> tracks;

  const UserPlaylist({
    required this.id,
    required this.name,
    this.tracks = const [],
  });

  UserPlaylist copyWith({String? name, List<Track>? tracks}) {
    return UserPlaylist(
      id: id,
      name: name ?? this.name,
      tracks: tracks ?? this.tracks,
    );
  }
}

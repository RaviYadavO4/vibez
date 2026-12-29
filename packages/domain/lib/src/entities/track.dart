class Track {
  final String id;
  final String title;
  final String artist;
  final String artworkUrl;
  final String streamUrl;
  final int duration;
  final bool isStreamable;

  const Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.artworkUrl,
    required this.streamUrl,
    required this.duration,
    this.isStreamable = true,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'Unknown',
      artist: json['artist'] ?? 'Unknown Artist',
      artworkUrl: json['artworkUrl'] ?? '',
      streamUrl: json['streamUrl'] ?? '',
      duration: json['duration'] ?? 0,
      isStreamable: json['isStreamable'] ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'artist': artist,
    'artworkUrl': artworkUrl,
    'streamUrl': streamUrl,
    'duration': duration,
    'isStreamable': isStreamable,
  };
}

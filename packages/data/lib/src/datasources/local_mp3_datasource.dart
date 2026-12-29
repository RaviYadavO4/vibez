import '../../data.dart';

class LocalMp3DataSource {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  Future<List<Track>> scanDeviceMp3s() async {
    final audioStatus = await Permission.audio.request();
    final storageStatus = audioStatus.isGranted
        ? audioStatus
        : await Permission.storage.request();

    if (!audioStatus.isGranted && !storageStatus.isGranted) return [];

    final songs = await _audioQuery.querySongs(
      sortType: SongSortType.DATE_ADDED,
      orderType: OrderType.DESC_OR_GREATER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );

    return songs
        .where((s) => (s.duration ?? 0) > 10000 && s.data.isNotEmpty)
        .map(
          (s) => Track(
            id: 'local_${s.id}',
            title: s.title,
            artist: s.artist ?? 'Local Audio',
            artworkUrl: '',
            streamUrl: s.data,
            duration: ((s.duration ?? 0) / 1000).round(),
          ),
        )
        .toList();
  }
}

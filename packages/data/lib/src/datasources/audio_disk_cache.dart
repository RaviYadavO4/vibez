import '../../data.dart';

class AudioDiskCache {
  final Dio _dio;
  Directory? _cacheDir;

  AudioDiskCache(this._dio);

  Future<Directory> _getDir() async {
    if (_cacheDir != null) return _cacheDir!;
    final base = await getApplicationCacheDirectory();
    final dir = Directory('${base.path}/vibez_audio_cache');
    if (!await dir.exists()) await dir.create(recursive: true);
    _cacheDir = dir;
    return dir;
  }

  Future<String?> getCachedFilePath(String trackId) async {
    final dir = await _getDir();
    final safeId = trackId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final file = File('${dir.path}/$safeId.mp3');
    if (await file.exists() && await file.length() > 10240) {
      return file.path;
    }
    return null;
  }

  Future<void> cacheTrack(Track track) async {
    if (track.streamUrl.isEmpty || track.streamUrl.startsWith('/')) return;
    try {
      final existing = await getCachedFilePath(track.id);
      if (existing != null) return;

      final dir = await _getDir();
      final safeId = track.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      await _dio.download(track.streamUrl, '${dir.path}/$safeId.mp3');
    } catch (_) {}
  }

  Future<String> getCacheSizeLabel() async {
    final dir = await _getDir();
    int bytes = 0;
    await for (final entity in dir.list()) {
      if (entity is File) bytes += await entity.length();
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> clearCache() async {
    final dir = await _getDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
      _cacheDir = null;
    }
  }
}

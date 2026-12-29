import '../../data.dart';

final remoteMusicDataSourceProvider = Provider<RemoteMusicDataSource>((ref) {
  return RemoteMusicDataSource(ref.watch(dioClientProvider).dio);
});

final localMp3DataSourceProvider = Provider<LocalMp3DataSource>((ref) {
  return LocalMp3DataSource();
});

final audioDiskCacheProvider = Provider<AudioDiskCache>((ref) {
  return AudioDiskCache(ref.watch(dioClientProvider).dio);
});

final musicRepositoryProvider = Provider<MusicRepository>((ref) {
  return MusicRepositoryImpl(
    remote: ref.watch(remoteMusicDataSourceProvider),
    localMp3: ref.watch(localMp3DataSourceProvider),
  );
});

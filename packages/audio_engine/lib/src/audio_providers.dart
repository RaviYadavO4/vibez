import '../audio_engine.dart';

final audioEngineProvider = ChangeNotifierProvider<VibezAudioEngine>((ref) {
  final diskCache = ref.watch(audioDiskCacheProvider);
  return VibezAudioEngine(diskCache);
});

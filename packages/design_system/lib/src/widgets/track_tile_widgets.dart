import '../../design_system.dart';

class TrackTileWidgets {
  static Widget fallbackArt({double size = 52}) {
    return Container(
      width: size,
      height: size,
      color: AppColors.surfaceLight,
      child: const Icon(
        Icons.music_note_rounded,
        color: AppColors.accent,
        size: 24,
      ),
    );
  }

  static String formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

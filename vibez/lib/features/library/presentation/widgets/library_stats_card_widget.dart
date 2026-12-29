import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';
import 'package:data/data.dart';
import 'package:vibez/core/core_app.dart';

class LibraryStatsCardWidget extends ConsumerStatefulWidget {
  const LibraryStatsCardWidget({super.key});

  @override
  ConsumerState<LibraryStatsCardWidget> createState() =>
      _LibraryStatsCardWidgetState();
}

class _LibraryStatsCardWidgetState
    extends ConsumerState<LibraryStatsCardWidget> {
  String _cacheSize = '0.0 MB';

  @override
  void initState() {
    super.initState();
    _refreshCache();
  }

  Future<void> _refreshCache() async {
    final size = await ref.read(audioDiskCacheProvider).getCacheSizeLabel();
    if (mounted) setState(() => _cacheSize = size);
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(statsProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.accent.withValues(alpha: 0.2),
              AppColors.surface.withValues(alpha: 0.92),
            ],
          ),
          borderRadius: AppRadius.lgBorder,
          border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                LibraryMetricBoxWidget(
                  icon: Icons.headphones_rounded,
                  value: '${stats.totalMinutes}m',
                  label: 'Listened',
                ),
                const SizedBox(width: 8),
                LibraryMetricBoxWidget(
                  icon: Icons.graphic_eq_rounded,
                  value: '${stats.totalPlays}',
                  label: 'Played',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      await ref.read(audioDiskCacheProvider).clearCache();
                      await _refreshCache();
                      if (context.mounted) {
                        context.showVibezSnack('Offline audio cache cleared');
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _cacheSize,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(
                                Icons.delete_sweep_rounded,
                                size: 14,
                                color: AppColors.accent,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Clear Cache',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (stats.totalPlays > 0) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.accent,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Top Vibe: ${stats.topTrack}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LibraryMetricBoxWidget extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const LibraryMetricBoxWidget({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 13.5, color: AppColors.accent),
                const SizedBox(width: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

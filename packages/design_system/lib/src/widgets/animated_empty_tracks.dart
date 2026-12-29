import '../../design_system.dart';

class AnimatedEmptyTracks extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const AnimatedEmptyTracks({
    super.key,
    this.title = 'No Tracks Available',
    this.subtitle = 'This creator hasn’t uploaded any public tracks yet',
    this.icon = Icons.music_off_rounded,
  });

  @override
  State<AnimatedEmptyTracks> createState() => _AnimatedEmptyTracksState();
}

class _AnimatedEmptyTracksState extends State<AnimatedEmptyTracks>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 38),
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          final t = _pulse.value;
          final scale = 1.0 + (0.12 * (1 - (2 * t - 1).abs()));
          final ringSize = 68.0 + (68.0 * t);
          final ringOpacity = (1.0 - t).clamp(0.0, 1.0) * 0.4;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 136,
                height: 136,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: ringSize,
                      height: ringSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accent.withValues(
                            alpha: ringOpacity,
                          ),
                          width: 1.5,
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surface.withValues(alpha: 0.9),
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.3),
                              blurRadius: 22,
                            ),
                          ],
                        ),
                        child: Icon(
                          widget.icon,
                          size: 30,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: AppColors.muted.withValues(alpha: 0.85),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

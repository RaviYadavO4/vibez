import '../../design_system.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final Alignment glowAlignment;
  final double glowRadius;

  const AppBackground({
    super.key,
    required this.child,
    this.glowAlignment = const Alignment(0.6, -0.9),
    this.glowRadius = 1.15,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background,
        gradient: RadialGradient(
          center: glowAlignment,
          radius: glowRadius,
          colors: [
            AppColors.accent.withValues(alpha: 0.22),
            AppColors.background,
          ],
          stops: const [0.0, 0.72],
        ),
      ),
      child: child,
    );
  }
}

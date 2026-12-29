import '../../design_system.dart';

extension VibezThemeX on BuildContext {
  BoxDecoration glassBox({double radius = AppRadius.md}) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1),
    );
  }

  BoxDecoration accentGlowBox({double radius = AppRadius.pill}) {
    return BoxDecoration(
      gradient: AppGradients.orange,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: AppColors.accent.withValues(alpha: 0.42),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}

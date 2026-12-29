import '../../design_system.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.accent,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.glowOrange,
        surface: AppColors.surface,
      ),
      fontFamily: 'Roboto',
      useMaterial3: true,
    );
  }
}

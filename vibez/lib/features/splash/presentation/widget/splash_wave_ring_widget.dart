import 'package:design_system/design_system.dart';

class SplashPulseRingsWidget extends StatelessWidget {
  final double progress;
  const SplashPulseRingsWidget({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -55),
      child: Stack(
        alignment: Alignment.center,
        children: [
          _WaveRing(progress: progress),
          _WaveRing(progress: (progress + 0.5) % 1.0),
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.accent.withValues(alpha: 0.25),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveRing extends StatelessWidget {
  final double progress;
  const _WaveRing({required this.progress});

  @override
  Widget build(BuildContext context) {
    final size = 165.0 + (155.0 * progress);
    final opacity = (1.0 - progress).clamp(0.0, 1.0) * 0.34;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.accent.withValues(alpha: opacity),
          width: 1.5,
        ),
      ),
    );
  }
}

class SplashLogoSectionWidget extends StatelessWidget {
  final Animation<double> fadeAnim;
  final Animation<double> scaleAnim;

  const SplashLogoSectionWidget({
    super.key,
    required this.fadeAnim,
    required this.scaleAnim,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fadeAnim,
      child: ScaleTransition(
        scale: scaleAnim,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/splash/splash_logo.png',
              width: 185,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: context.accentGlowBox(radius: 48),
                    child: const Icon(
                      Icons.graphic_eq_rounded,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'VIBEZ',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4.5,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'FEEL THE BEAT',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 3.5,
                color: Colors.white.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SplashBottomProgressWidget extends StatelessWidget {
  final Animation<double> fadeAnim;
  const SplashBottomProgressWidget({super.key, required this.fadeAnim});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 56,
      child: FadeTransition(
        opacity: fadeAnim,
        child: SizedBox(
          width: 36,
          height: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: const LinearProgressIndicator(
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
        ),
      ),
    );
  }
}

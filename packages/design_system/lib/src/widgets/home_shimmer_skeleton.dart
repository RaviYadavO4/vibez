import '../../design_system.dart';

class HomeShimmerSkeleton extends StatefulWidget {
  const HomeShimmerSkeleton({super.key});

  @override
  State<HomeShimmerSkeleton> createState() => _HomeShimmerSkeletonState();
}

class _HomeShimmerSkeletonState extends State<HomeShimmerSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = (_controller.value * 2) - 0.5;
        final shimmerGradient = LinearGradient(
          begin: Alignment(slide - 1.0, -0.3),
          end: Alignment(slide + 1.0, 0.3),
          colors: [
            Colors.white.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.14),
            Colors.white.withValues(alpha: 0.05),
          ],
          stops: const [0.1, 0.5, 0.9],
        );

        Widget box(double w, double h, {double r = 12}) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            gradient: shimmerGradient,
            borderRadius: BorderRadius.circular(r),
          ),
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 205,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: box(double.infinity, 160, r: 20)),
                          const SizedBox(height: 10),
                          box(110, 13, r: 6),
                          const SizedBox(height: 6),
                          box(80, 10, r: 6),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: box(double.infinity, 160, r: 20)),
                          const SizedBox(height: 10),
                          box(110, 13, r: 6),
                          const SizedBox(height: 6),
                          box(80, 10, r: 6),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              box(140, 16, r: 8),
              const SizedBox(height: 14),
              ...List.generate(
                5,
                (_) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      box(52, 52, r: 12),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            box(165, 13, r: 6),
                            const SizedBox(height: 7),
                            box(105, 10, r: 6),
                          ],
                        ),
                      ),
                      box(34, 11, r: 6),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

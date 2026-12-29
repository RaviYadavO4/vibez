import '../../design_system.dart';

class TracksShimmerList extends StatefulWidget {
  final int itemCount;
  final bool showArtistCircles;

  const TracksShimmerList({
    super.key,
    this.itemCount = 6,
    this.showArtistCircles = false,
  });

  @override
  State<TracksShimmerList> createState() => _TracksShimmerListState();
}

class _TracksShimmerListState extends State<TracksShimmerList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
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
        final grad = LinearGradient(
          begin: Alignment(slide - 1, 0),
          end: Alignment(slide + 1, 0),
          colors: [
            Colors.white.withValues(alpha: 0.05),
            Colors.white.withValues(alpha: 0.14),
            Colors.white.withValues(alpha: 0.05),
          ],
        );

        Widget box(double w, double h, {double r = 10}) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            gradient: grad,
            borderRadius: BorderRadius.circular(r),
          ),
        );

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: List.generate(
              widget.itemCount,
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
                          box(160, 13, r: 6),
                          const SizedBox(height: 7),
                          box(100, 10, r: 6),
                        ],
                      ),
                    ),
                    box(32, 11, r: 6),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

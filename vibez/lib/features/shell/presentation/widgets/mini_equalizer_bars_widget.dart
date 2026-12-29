import 'package:design_system/design_system.dart';

class MiniEqualizerBarsWidget extends StatefulWidget {
  final bool isPlaying;
  const MiniEqualizerBarsWidget({super.key, required this.isPlaying});

  @override
  State<MiniEqualizerBarsWidget> createState() =>
      _MiniEqualizerBarsWidgetState();
}

class _MiniEqualizerBarsWidgetState extends State<MiniEqualizerBarsWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _eqController;

  @override
  void initState() {
    super.initState();
    _eqController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    if (widget.isPlaying) _eqController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant MiniEqualizerBarsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_eqController.isAnimating) {
      _eqController.repeat(reverse: true);
    } else if (!widget.isPlaying && _eqController.isAnimating) {
      _eqController.stop();
    }
  }

  @override
  void dispose() {
    _eqController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _eqController,
      builder: (_, __) {
        final v = _eqController.value;
        return SizedBox(
          width: 12,
          height: 11,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Bar(height: 4 + (7 * v)),
              _Bar(height: 11 - (6 * v)),
              _Bar(height: 5 + (6 * ((v + 0.5) % 1.0))),
            ],
          ),
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  final double height;
  const _Bar({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2.5,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

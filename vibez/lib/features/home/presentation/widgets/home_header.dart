import 'package:design_system/design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:vibez/core/core_app.dart';
import 'package:vibez/shared/shared_widgets.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              VibezCircleIconButton(
                icon: Icons.graphic_eq_rounded,
                iconColor: AppColors.accent,
                size: 44,
                iconSize: 24,
                onTap: () {},
              ),
              VibezCircleIconButton(
                icon: Icons.search_rounded,
                size: 44,
                onTap: () => context.go(AppRoutes.search),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Hello 👋, VIBEZ',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }
}

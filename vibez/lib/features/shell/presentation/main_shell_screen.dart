import 'package:flutter/services.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:go_router/go_router.dart';

import 'widgets/glass_bottom_nav.dart';
import 'widgets/vibez_mini_player.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;
  const MainShellScreen({super.key, required this.navigationShell});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  DateTime? _lastBackPress;

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (currentIndex != 0) {
          widget.navigationShell.goBranch(0);
          return;
        }
        final now = DateTime.now();
        if (_lastBackPress == null ||
            now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
          _lastBackPress = now;
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Press back again to exit',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: AppColors.surfaceLight,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.fromLTRB(70, 0, 70, 100),
              shape: RoundedRectangleBorder(borderRadius: AppRadius.pillBorder),
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            widget.navigationShell,
            const Positioned(
              left: 0,
              right: 0,
              bottom: 92,
              child: VibezMiniPlayer(),
            ),
            Positioned(
              left: 40,
              right: 40,
              bottom: 22,
              child: GlassBottomNav(
                currentIndex: currentIndex,
                onTap: (i) {
                  HapticFeedback.selectionClick();
                  widget.navigationShell.goBranch(
                    i,
                    initialLocation: i == currentIndex,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

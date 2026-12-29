import 'package:flutter/services.dart';
import 'package:design_system/design_system.dart';

class LibraryTabPillsWidget extends StatelessWidget {
  final int selectedIndex;
  final int likedCount;
  final int playlistCount;
  final int deviceCount;
  final ValueChanged<int> onChanged;

  const LibraryTabPillsWidget({
    super.key,
    required this.selectedIndex,
    required this.likedCount,
    required this.playlistCount,
    required this.deviceCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tabs = [
      'All',
      'Liked ($likedCount)',
      'Playlists ($playlistCount)',
      'Device ($deviceCount)',
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = selectedIndex == index;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              decoration: isSelected
                  ? context.accentGlowBox()
                  : context.glassBox(radius: AppRadius.pill),
              child: Text(
                tabs[index],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.muted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

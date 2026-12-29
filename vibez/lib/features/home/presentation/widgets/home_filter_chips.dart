import 'package:design_system/design_system.dart';

class HomeFilterChips extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const HomeFilterChips({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  static const List<Map<String, dynamic>> _chips = [
    {'label': 'All', 'icon': null},
    {'label': 'Trending', 'icon': null},
    {'label': 'Liked', 'icon': Icons.favorite_rounded},
    {'label': 'My playlists', 'icon': Icons.queue_music_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 0, 12),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          padding: const EdgeInsets.only(right: 20),
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: _chips.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final chip = _chips[index];
            final selected = selectedIndex == index;
            final IconData? icon = chip['icon'];

            return GestureDetector(
              onTap: () => onSelected(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: selected
                    ? BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: AppRadius.pillBorder,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      )
                    : BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: AppRadius.pillBorder,
                      ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        size: 14,
                        color: selected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      chip['label'],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: selected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:design_system/design_system.dart';

class SearchInputBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final bool isListening;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onMicTap;

  const SearchInputBarWidget({
    super.key,
    required this.controller,
    required this.query,
    required this.isListening,
    required this.onChanged,
    required this.onClear,
    required this.onMicTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: AppRadius.pillBorder,
          border: Border.all(
            color: isListening
                ? AppColors.accent
                : Colors.white.withValues(alpha: 0.12),
            width: isListening ? 1.5 : 1,
          ),
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(color: AppColors.ink, fontSize: 13.5),
          decoration: InputDecoration(
            hintText: isListening
                ? 'Listening... Speak now'
                : 'Search a song, artist...',
            hintStyle: TextStyle(
              color: isListening
                  ? AppColors.accent
                  : Colors.white.withValues(alpha: 0.65),
              fontSize: 13,
            ),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: Colors.white.withValues(alpha: 0.75),
              size: 20,
            ),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (query.isNotEmpty)
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.ink,
                      size: 18,
                    ),
                    onPressed: onClear,
                  ),
                IconButton(
                  onPressed: onMicTap,
                  icon: Icon(
                    isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                    color: isListening ? AppColors.accent : Colors.white70,
                    size: 21,
                  ),
                ),
              ],
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
          ),
        ),
      ),
    );
  }
}

import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:data/data.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/router/app_router.dart';
import '../../../../providers/vibez_state_providers.dart';

class SearchRecommendedGrid extends ConsumerWidget {
  final ValueChanged<String> onCategoryTap;
  const SearchRecommendedGrid({super.key, required this.onCategoryTap});

  static const List<Map<String, dynamic>> _pillItems = [
    {
      'label': 'New Releases',
      'query': 'Trending',
      'bg': Color(0xFFFFFFFF),
      'text': Color(0xFF111111),
    },
    {
      'label': 'Made for you',
      'query': 'Chill',
      'bg': Color(0xFFF5B727),
      'text': Color(0xFF111111),
    },
    {
      'label': 'Electronic',
      'query': 'Electronic',
      'bg': Color(0xFF8B5CF6),
      'text': Colors.white,
    },
    {
      'label': 'Bollywood',
      'query': 'Bollywood',
      'bg': Color(0xFFFF5722),
      'text': Colors.white,
    },
    {
      'label': 'Hip-hop',
      'query': 'Hip Hop',
      'bg': Color(0xFFD6C2A8),
      'text': Color(0xFF111111),
    },
    {
      'label': 'Love',
      'query': 'Romantic',
      'bg': Color(0xFF5FA8B2),
      'text': Colors.white,
    },
    {
      'label': 'Lo-fi',
      'query': 'Lofi',
      'bg': Color(0xFF3B28CC),
      'text': Colors.white,
    },
    {
      'label': 'Pop',
      'query': 'Pop',
      'bg': Color(0xFFD926AA),
      'text': Colors.white,
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artistsAsync = ref.watch(topArtistsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 185),
      physics: const BouncingScrollPhysics(),
      children: [
        const Text(
          'Browse Categories',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _pillItems.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 12,
            childAspectRatio: 2.75,
          ),
          itemBuilder: (context, index) {
            final item = _pillItems[index];
            return GestureDetector(
              onTap: () => onCategoryTap(item['query']),
              child: Container(
                padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
                decoration: BoxDecoration(
                  color: item['bg'] as Color,
                  borderRadius: AppRadius.pillBorder,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black12,
                      ),
                      child: Icon(
                        Icons.music_note_rounded,
                        size: 20,
                        color: item['text'] as Color,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item['label'],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: item['text'] as Color,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        artistsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (artists) {
            if (artists.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                const Text(
                  'Top Creators',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: artists.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final ar = artists[index];
                      return GestureDetector(
                        onTap: () => context.push(
                          AppRoutes.detail,
                          extra: DetailRouteArgs(
                            title: ar.name,
                            subtitle: 'ARTIST',
                            imageUrl: ar.avatarUrl,
                            description: ar.bio,
                            tracksFuture: ref
                                .read(musicRepositoryProvider)
                                .getArtistTracks(ar.id),
                            isCircularImage: true,
                          ),
                        ),
                        child: SizedBox(
                          width: 72,
                          child: Column(
                            children: [
                              Container(
                                width: 62,
                                height: 62,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.surfaceLight,
                                ),
                                child: ClipOval(
                                  child: Image.network(
                                    ar.avatarUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.person_rounded,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                ar.name,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.ink,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

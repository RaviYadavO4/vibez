import 'package:core/core.dart';
import 'package:domain/domain.dart';
import 'package:design_system/design_system.dart';
import 'package:go_router/go_router.dart';

import '../../features/features.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

class PlayerRouteArgs {
  final Track track;
  final bool loadFromStream;
  final List<Track>? queueContext;

  const PlayerRouteArgs({
    required this.track,
    this.loadFromStream = true,
    this.queueContext,
  });
}

class DetailRouteArgs {
  final String title;
  final String subtitle;
  final String imageUrl;
  final String description;
  final List<Track> tracks;
  final Future<List<Track>>? tracksFuture;
  final bool isCircularImage;
  final String? heroTag;

  const DetailRouteArgs({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.description,
    this.tracks = const [],
    this.tracksFuture,
    this.isCircularImage = false,
    this.heroTag,
  });
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SplashScreen(),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, __) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (_, __) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (_, __) => const LibraryScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.detail,
        builder: (_, state) {
          final args = state.extra as DetailRouteArgs;
          return DetailScreen(
            title: args.title,
            subtitle: args.subtitle,
            imageUrl: args.imageUrl,
            description: args.description,
            tracks: args.tracks,
            tracksFuture: args.tracksFuture,
            isCircularImage: args.isCircularImage,
            heroTag: args.heroTag,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.userPlaylist,
        builder: (_, state) {
          final pl = state.extra as UserPlaylist;
          return UserPlaylistScreen(playlist: pl);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.player,
        pageBuilder: (context, state) {
          final extra = state.extra;
          final args = extra is PlayerRouteArgs
              ? extra
              : PlayerRouteArgs(track: extra as Track);
          return CustomTransitionPage(
            key: state.pageKey,
            opaque: false,
            transitionDuration: const Duration(milliseconds: 360),
            reverseTransitionDuration: const Duration(milliseconds: 320),
            child: PlayerScreen(
              track: args.track,
              loadFromStream: args.loadFromStream,
              queueContext: args.queueContext,
            ),
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
                child: child,
              );
            },
          );
        },
      ),
    ],
  );
});

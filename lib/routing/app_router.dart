import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:f1_mate/core/constants/app_colors.dart';
import 'package:f1_mate/features/home/presentation/screens/home_screen.dart';
import 'package:f1_mate/features/more/presentation/screens/more_screen.dart';
import 'package:f1_mate/features/schedule/presentation/screens/schedule_screen.dart';
import 'package:f1_mate/features/standings/presentation/screens/standings_screen.dart';
import 'package:f1_mate/features/live_timing/presentation/screens/live_timing_screen.dart';
import 'package:f1_mate/features/drivers/presentation/screens/drivers_list_screen.dart';
import 'package:f1_mate/features/drivers/presentation/screens/driver_profile_screen.dart';
import 'package:f1_mate/features/results/presentation/screens/race_result_screen.dart';

// ---------------------------------------------------------------------------
// Navigation keys
// ---------------------------------------------------------------------------

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _scheduleNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'schedule');
final _liveNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'live');
final _standingsNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'standings');
final _moreNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'more');

// ---------------------------------------------------------------------------
// Router provider
// ---------------------------------------------------------------------------

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // Home
          StatefulShellBranch(
            navigatorKey: _homeNavigatorKey,
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Schedule
          StatefulShellBranch(
            navigatorKey: _scheduleNavigatorKey,
            routes: [
              GoRoute(
                path: '/schedule',
                builder: (context, state) => const ScheduleScreen(),
              ),
            ],
          ),
          // Live
          StatefulShellBranch(
            navigatorKey: _liveNavigatorKey,
            routes: [
              GoRoute(
                path: '/live',
                builder: (context, state) => const LiveTimingScreen(),
              ),
            ],
          ),
          // Standings
          StatefulShellBranch(
            navigatorKey: _standingsNavigatorKey,
            routes: [
              GoRoute(
                path: '/standings',
                builder: (context, state) => const StandingsScreen(),
              ),
            ],
          ),
          // More
          StatefulShellBranch(
            navigatorKey: _moreNavigatorKey,
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'drivers',
                    builder: (context, state) => const DriversListScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // Top-level routes (shown without bottom nav)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/results/:year/:round',
        builder: (context, state) {
          final year = state.pathParameters['year'] ?? '';
          final round = state.pathParameters['round'] ?? '';
          final raceName = state.uri.queryParameters['name'] ?? 'Race';
          return RaceResultScreen(
            year: year,
            round: round,
            raceName: raceName,
          );
        },
      ),
    ],
  );
});

// ---------------------------------------------------------------------------
// ScaffoldWithNavBar
// ---------------------------------------------------------------------------

class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border(
            top: BorderSide(
              color: AppColors.divider,
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: navigationShell.currentIndex,
          onTap: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.white,
          selectedItemColor: AppColors.f1Red,
          unselectedItemColor: AppColors.textSecondary,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.sensors_outlined),
              activeIcon: Icon(Icons.sensors),
              label: 'Live',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.emoji_events_outlined),
              activeIcon: Icon(Icons.emoji_events),
              label: 'Standings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.more_horiz),
              activeIcon: Icon(Icons.more_horiz),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}

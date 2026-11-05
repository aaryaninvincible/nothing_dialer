import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/contact_model.dart';
import '../../features/call_screen/presentation/active_call_screen.dart';
import '../../features/call_screen/presentation/incoming_call_screen.dart';
import '../../features/contacts/presentation/contact_detail_screen.dart';
import '../../features/contacts/presentation/contacts_screen.dart';
import '../../features/customization/presentation/customization_dashboard_screen.dart';
import '../../features/dialer/presentation/dialer_screen.dart';
import '../../features/favourites/presentation/favourites_screen.dart';
import '../../features/more/presentation/more_screen.dart';
import '../../features/recents/presentation/recents_screen.dart';
import '../../features/recordings/presentation/recordings_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/studio/presentation/font_studio_screen.dart';
import '../../features/studio/presentation/incoming_call_studio_screen.dart';
import '../widgets/frosted_nav_bar.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/dialer',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: Stack(
            children: [
              child,
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FrostedNavBar(
                  currentIndex: _calculateSelectedIndex(state.matchedLocation),
                  onTap: (index) {
                    switch (index) {
                      case 0:
                        context.go('/favourites');
                        break;
                      case 1:
                        context.go('/recents');
                        break;
                      case 2:
                        context.go('/dialer');
                        break;
                      case 3:
                        context.go('/contacts');
                        break;
                      case 4:
                        context.go('/more');
                        break;
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
      routes: [
        GoRoute(
          path: '/favourites',
          pageBuilder: (context, state) => const NoTransitionPage(child: FavouritesScreen()),
        ),
        GoRoute(
          path: '/recents',
          pageBuilder: (context, state) => const NoTransitionPage(child: RecentsScreen()),
        ),
        GoRoute(
          path: '/dialer',
          pageBuilder: (context, state) => const NoTransitionPage(child: DialerScreen()),
        ),
        GoRoute(
          path: '/contacts',
          pageBuilder: (context, state) => const NoTransitionPage(child: ContactsScreen()),
        ),
        GoRoute(
          path: '/more',
          pageBuilder: (context, state) => const NoTransitionPage(child: MoreScreen()),
        ),
      ],
    ),
    // Full screen overlay routes (outside bottom nav shell)
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/contacts/detail',
      builder: (context, state) {
        final contact = state.extra as ContactModel;
        return ContactDetailScreen(contact: contact);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/incoming_call',
      builder: (context, state) => const IncomingCallScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/active_call',
      builder: (context, state) => const ActiveCallScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/studio/incoming',
      builder: (context, state) {
        final contact = state.extra as ContactModel?;
        return IncomingCallStudioScreen(targetContact: contact);
      },
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/studio/font',
      builder: (context, state) => const FontStudioScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/recordings',
      builder: (context, state) => const RecordingsScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/customization',
      builder: (context, state) => const CustomizationDashboardScreen(),
    ),
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);

int _calculateSelectedIndex(String location) {
  if (location.startsWith('/favourites')) return 0;
  if (location.startsWith('/recents')) return 1;
  if (location.startsWith('/dialer')) return 2;
  if (location.startsWith('/contacts')) return 3;
  if (location.startsWith('/more')) return 4;
  return 2;
}

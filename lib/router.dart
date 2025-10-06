import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/firebase/firebase_init.dart';
import 'features/onboarding/welcome_page.dart';
import 'features/auth/sign_in_page.dart';
import 'features/household/household_choice_page.dart';
import 'features/household/create_household_page.dart';
import 'features/household/join_household_page.dart';
import 'features/rooms/rooms_page.dart';
import 'features/rooms/room_form_page.dart';
import 'features/rooms/room_detail_page.dart';
import 'features/tasks/task_catalog_page.dart';
import 'features/planning/planning_page.dart';
import 'features/shop/shop_page.dart';
import 'features/leaderboard/leaderboard_page.dart';
import 'features/settings/settings_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/gate',
    routes: [
      GoRoute(path: '/gate', builder: (c, s) => const _AuthGate()),
      GoRoute(path: '/welcome', builder: (c, s) => const WelcomePage()),
      GoRoute(path: '/signin', builder: (c, s) => const SignInPage()),
      GoRoute(path: '/household/choice', builder: (c, s) => const HouseholdChoicePage()),
      GoRoute(path: '/household/create', builder: (c, s) => const CreateHouseholdPage()),
      GoRoute(path: '/household/join', builder: (c, s) => const JoinHouseholdPage()),
      ShellRoute(
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (c, s) => const RoomsPage()),
          GoRoute(path: '/rooms/new', builder: (c, s) => const RoomFormPage()),
          GoRoute(path: '/rooms/:id', builder: (c, s) {
            final id = s.pathParameters['id']!;
            return RoomDetailPage(roomId: id);
          }),
          GoRoute(path: '/tasks/catalog/:rid/:rtype', builder: (c, s) {
            final rid = s.pathParameters['rid']!;
            final rtype = s.pathParameters['rtype']!;
            return TaskCatalogPage(roomId: rid, roomType: rtype);
          }),
          GoRoute(path: '/planning', builder: (c, s) => const PlanningPage()),
          GoRoute(path: '/shop', builder: (c, s) => const ShopPage()),
          GoRoute(path: '/house', builder: (c, s) => const LeaderboardPage()),
          GoRoute(path: '/settings', builder: (c, s) => const SettingsPage()),
        ],
      ),
    ],
  );
});

class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userStreamProvider);
    return user.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Erreur: $e'))),
      data: (u) {
        if (u == null) return const WelcomePage();
        // TODO: si pas de foyer, aller vers HouseholdChoicePage
        return const RoomsPage();
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.child});
  final Widget child;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final _tabs = ['/', '/planning', '/shop', '/house', '/settings'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: widget.child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
          if (mounted) context.go(_tabs[i]);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.cleaning_services_outlined), label: 'Pièces'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'Planning'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Magasin'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Maison'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Réglages'),
        ],
      ),
    );
  }
}

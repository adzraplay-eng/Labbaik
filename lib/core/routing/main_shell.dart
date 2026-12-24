import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/authentication/presentation/auth_providers.dart';
import '../constants/app_strings.dart';
import 'app_routes.dart';

/// The frame around the five main tabs: the page on top, the bottom
/// navigation bar below. Each tab remembers where you were inside it.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const int _ibadahIndex = 1;
  static const int _profileIndex = 4;

  void _select(BuildContext context, WidgetRef ref, int index) {
    final session = ref.read(authStateProvider);
    final isGuest = session.hasValue && session.value == null;

    // Guests tapping Profil get the login page on top of the current tab, so
    // "back" returns them to where they were.
    if (index == _profileIndex && isGuest) {
      context.push(
        Uri(
          path: AppRoutes.login,
          queryParameters: {AppRoutes.fromParameter: AppRoutes.profile},
        ).toString(),
      );
      return;
    }
    // Tapping the current tab again returns to its first page. A guest also
    // gets the first page of Ibadah: after signing out it may remember the
    // journal, which would ask them to sign in again.
    shell.goBranch(
      index,
      initialLocation:
          index == shell.currentIndex || (isGuest && index == _ibadahIndex),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Back on the first page of another tab goes to Home before the app
    // closes. Pages inside a tab still go back first.
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: _buildScaffold(context, ref),
    );
  }

  Widget _buildScaffold(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => _select(context, ref, index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: AppStrings.home,
          ),
          NavigationDestination(
            icon: Icon(Icons.mosque_outlined),
            selectedIcon: Icon(Icons.mosque),
            label: AppStrings.ibadah,
          ),
          NavigationDestination(
            icon: Icon(Icons.volunteer_activism_outlined),
            selectedIcon: Icon(Icons.volunteer_activism),
            label: AppStrings.sedekah,
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: AppStrings.knowledgeShort,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: AppStrings.profile,
          ),
        ],
      ),
    );
  }
}

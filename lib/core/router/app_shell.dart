import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'routes.dart';

/// The bottom navigation. The raised button in the middle opens the attendance
/// scanner, so it is one tap away from every main screen.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _scanIndex = 2;
  static const _scanSize = 60.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final branch = shell.currentIndex;
    void scan() => context.push(Routes.scan);

    return Scaffold(
      body: shell,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox.square(
        dimension: _scanSize,
        child: FloatingActionButton(
          heroTag: null,
          tooltip: l10n.recordAttendance,
          onPressed: scan,
          elevation: 4,
          highlightElevation: 2,
          backgroundColor: context.colors.primary,
          foregroundColor: context.colors.onPrimary,
          // A ring in the color of the bar separates the button from the page.
          shape: CircleBorder(
            side: BorderSide(
              color: Theme.of(context).navigationBarTheme.backgroundColor!,
              width: 4,
            ),
          ),
          child: const Icon(Icons.qr_code_scanner_rounded, size: 28),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppColors.deepBlue.withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          height: 72,
          selectedIndex: branch < _scanIndex ? branch : branch + 1,
          onDestinationSelected: (index) {
            if (index == _scanIndex) {
              scan();
              return;
            }
            final next = index < _scanIndex ? index : index - 1;
            shell.goBranch(next, initialLocation: next == branch);
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home_rounded),
              label: l10n.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: const Icon(Icons.calendar_month_rounded),
              label: l10n.schedule,
            ),
            // The raised button covers this place. The word is under it.
            NavigationDestination(
              icon: const SizedBox.square(dimension: Sizes.icon),
              label: l10n.scan,
              tooltip: '',
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book_rounded),
              label: l10n.courses,
            ),
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view_rounded),
              label: l10n.more,
            ),
          ],
        ),
      ),
    );
  }
}

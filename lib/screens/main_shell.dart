import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'analytics_screen.dart';
import 'create_screen.dart';
import 'home_screen.dart';
import 'link_details_screen.dart';
import 'links_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final tab = state.currentTab;
    final selectedLink = state.selectedLink;

    return PopScope(
      canPop: selectedLink == null && tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (state.selectedLink != null) {
          state.closeLinkDetails();
        } else if (state.currentTab != 0) {
          state.setTab(0);
        }
      },
      child: Scaffold(
        backgroundColor: p.background,
        body: IndexedStack(
          index: tab,
          children: [
            HomeScreen(state: state),
            selectedLink != null
                ? LinkDetailsScreen(state: state, link: selectedLink)
                : LinksScreen(state: state),
            CreateScreen(state: state),
            AnalyticsScreen(state: state),
            SettingsScreen(state: state),
          ],
        ),
        bottomNavigationBar: _ShortifyBottomNav(
          currentIndex: tab,
          state: state,
          onTap: state.setTab,
        ),
      ),
    );
  }
}

class _ShortifyBottomNav extends StatelessWidget {
  const _ShortifyBottomNav({
    required this.currentIndex,
    required this.state,
    required this.onTap,
  });

  final int currentIndex;
  final AppState state;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final items = <_NavItemData>[
      _NavItemData(
        label: state.t('Home', 'হোম'),
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      _NavItemData(
        label: state.t('Links', 'লিংক'),
        icon: Icons.link_rounded,
        activeIcon: Icons.link_rounded,
      ),
      _NavItemData(
        label: state.t('Create', 'তৈরি'),
        icon: Icons.add_circle_outline_rounded,
        activeIcon: Icons.add_circle_rounded,
      ),
      _NavItemData(
        label: state.t('Analytics', 'অ্যানালিটিক্স'),
        icon: Icons.bar_chart_rounded,
        activeIcon: Icons.bar_chart_rounded,
      ),
      _NavItemData(
        label: state.t('Settings', 'সেটিংস'),
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings_rounded,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(items.length, (i) {
              final selected = i == currentIndex;
              final item = items[i];
              return Expanded(
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected ? item.activeIcon : item.icon,
                        size: 22,
                        color: selected ? AppColors.primary : p.textSecondary,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? AppColors.primary : p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

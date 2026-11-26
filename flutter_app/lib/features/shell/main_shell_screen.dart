import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/session_provider.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainShellScreen({super.key, required this.navigationShell});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  DateTime _lastTapTime = DateTime.fromMillisecondsSinceEpoch(0);
  bool _isSwitching = false;

  void _onTabTapped(int branchIndex) {
    // 1. Repeated taps on the active tab should be ignored to avoid redundant router rebuilds
    if (widget.navigationShell.currentIndex == branchIndex) {
      return;
    }

    // 2. Drop tap if a previous branch transition is still being processed
    if (_isSwitching) {
      return;
    }

    final now = DateTime.now();
    // 3. Debounce rapid tab switches (within 400ms) to prevent UI thread lockups and ANRs
    if (now.difference(_lastTapTime).inMilliseconds < 400) {
      return;
    }
    _lastTapTime = now;
    _isSwitching = true;

    // Switch branches cleanly without resetting state or re-firing network requests
    widget.navigationShell.goBranch(
      branchIndex,
      initialLocation: false,
    );

    // Release switching lock once the destination branch frame has rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _isSwitching = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final user = ref.watch(sessionProvider).currentUser;
    final isOrg = user?.isOrganization == true;

    final tabConfigs = isOrg
        ? [
            _TabConfig(
                label: loc.home,
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                branchIndex: 0),
            _TabConfig(
                label: loc.projectsTab,
                icon: Icons.domain_outlined,
                activeIcon: Icons.domain,
                branchIndex: 1),
            _TabConfig(
                label: loc.activityTab,
                icon: Icons.show_chart,
                activeIcon: Icons.show_chart,
                branchIndex: 2),
            _TabConfig(
                label: loc.reports,
                icon: Icons.insert_chart_outlined,
                activeIcon: Icons.insert_chart,
                branchIndex: 3),
            _TabConfig(
                label: loc.kycVerification,
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                branchIndex: 4),
          ]
        : [
            _TabConfig(
                label: loc.home,
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                branchIndex: 0),
            _TabConfig(
                label: loc.activityTab,
                icon: Icons.show_chart,
                activeIcon: Icons.show_chart,
                branchIndex: 2),
            _TabConfig(
                label: loc.reports,
                icon: Icons.insert_chart_outlined,
                activeIcon: Icons.insert_chart,
                branchIndex: 3),
            _TabConfig(
                label: loc.kycVerification,
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                branchIndex: 4),
          ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.navigationShell.currentIndex != 0) {
          widget.navigationShell.goBranch(0);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: widget.navigationShell,
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFDDE3EE), width: 1)),
          ),
          padding: EdgeInsets.only(
            top: 6,
            bottom: MediaQuery.of(context).padding.bottom > 0
                ? MediaQuery.of(context).padding.bottom
                : 8,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(tabConfigs.length, (index) {
              final tab = tabConfigs[index];
              final isActive =
                  widget.navigationShell.currentIndex == tab.branchIndex;

              return Expanded(
                child: InkWell(
                  onTap: () => _onTabTapped(tab.branchIndex),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 26,
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFFEEF4FF)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          isActive ? tab.activeIcon : tab.icon,
                          size: 20,
                          color: isActive
                              ? const Color(0xFF2563EB)
                              : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tab.label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive
                              ? const Color(0xFF2563EB)
                              : const Color(0xFF64748B),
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

class _TabConfig {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int branchIndex;

  const _TabConfig({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.branchIndex,
  });
}

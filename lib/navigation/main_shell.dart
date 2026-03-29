import 'package:flutter/material.dart';
import 'package:probashi_bondu/screens/tabs/documents_tab.dart';
import 'package:probashi_bondu/screens/tabs/home_tab.dart';
import 'package:probashi_bondu/screens/tabs/money_tab.dart';
import 'package:probashi_bondu/screens/tabs/profile_tab.dart';
import 'package:probashi_bondu/screens/tabs/tools_tab.dart';
import 'package:probashi_bondu/theme/pb_colors.dart';
import 'package:probashi_bondu/theme/pb_motion.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _tabs = [
    HomeTab(),
    ToolsTab(),
    MoneyTab(),
    DocumentsTab(),
    ProfileTab(),
  ];

  Widget _navIcon(IconData icon, int i) {
    final sel = _index == i;
    return AnimatedScale(
      scale: sel ? 1.08 : 1.0,
      duration: PbMotion.d(context, PbMotion.tap),
      curve: Curves.easeOutCubic,
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PbColors.pageBackground,
      body: AnimatedSwitcher(
        duration: PbMotion.d(context, PbMotion.tab),
        switchInCurve: PbMotion.ease,
        switchOutCurve: PbMotion.ease,
        transitionBuilder: (child, anim) {
          final curved = CurvedAnimation(parent: anim, curve: PbMotion.ease);
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.018),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
        layoutBuilder: (current, prev) => Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            ...prev,
            if (current != null) current,
          ],
        ),
        child: KeyedSubtree(
          key: ValueKey<int>(_index),
          child: _tabs[_index],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        surfaceTintColor: Colors.transparent,
        indicatorColor: PbColors.pastelTeal.withValues(alpha: 0.85),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: _navIcon(Icons.home_outlined, 0),
            selectedIcon: _navIcon(Icons.home_rounded, 0),
            label: 'হোম',
          ),
          NavigationDestination(
            icon: _navIcon(Icons.apps_outlined, 1),
            selectedIcon: _navIcon(Icons.apps_rounded, 1),
            label: 'টুলস',
          ),
          NavigationDestination(
            icon: _navIcon(Icons.hub_outlined, 2),
            selectedIcon: _navIcon(Icons.hub_rounded, 2),
            label: 'সেবা',
          ),
          NavigationDestination(
            icon: _navIcon(Icons.folder_outlined, 3),
            selectedIcon: _navIcon(Icons.folder_rounded, 3),
            label: 'নথি',
          ),
          NavigationDestination(
            icon: _navIcon(Icons.person_outline, 4),
            selectedIcon: _navIcon(Icons.person_rounded, 4),
            label: 'প্রোফাইল',
          ),
        ],
      ),
    );
  }
}

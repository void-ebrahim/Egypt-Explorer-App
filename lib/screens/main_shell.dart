import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_navigation.dart';
import '../services/place_service.dart';
import '../services/profile_service.dart';
import '../widgets/app_bottom_nav_bar.dart';
import 'chat/chat_screen.dart';
import 'explore/explore_screen.dart';
import 'home/home_screen.dart';
import 'plan/plan_trip_screen.dart';
import 'profile/profile_screen.dart';

/// The main frame of the app after signing in:
/// the 5 tabs + the bottom navigation bar.
///
/// IndexedStack keeps every tab alive, so switching tabs
/// does not lose what the user typed or scrolled.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  /// Loads what every screen needs about the signed-in user.
  /// Called by Splash, Login and Sign up before opening the shell.
  static Future<void> loadUserData() async {
    await ProfileService.instance.loadProfile();
    await PlaceService.instance.loadFavorites();
  }

  static const List<Widget> _tabs = [
    HomeScreen(), // 0
    ExploreScreen(), // 1
    PlanTripScreen(), // 2
    ChatScreen(), // 3
    ProfileScreen(), // 4
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppNavigation.tab,
      builder: (context, currentTab, _) {
        return Scaffold(
          backgroundColor: currentTab == AppNavigation.assistantTab
              ? AppColors.beige
              : AppColors.background,
          body: IndexedStack(index: currentTab, children: _tabs),
          bottomNavigationBar: AppBottomNavBar(
            currentIndex: currentTab,
            onTap: (index) => AppNavigation.tab.value = index,
          ),
        );
      },
    );
  }
}

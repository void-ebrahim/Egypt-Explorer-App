import 'package:flutter/material.dart';

import '../models/trip.dart';

/// Simple shared "remote control" for the main tabs.
///
/// Any screen can switch tabs or send a filter to Explore, for example:
///   AppNavigation.goToTab(context, AppNavigation.planTab);
class AppNavigation {
  AppNavigation._();

  static const int homeTab = 0;
  static const int exploreTab = 1;
  static const int planTab = 2;
  static const int assistantTab = 3;
  static const int profileTab = 4;

  /// The selected bottom-nav tab (MainShell listens to it).
  static final ValueNotifier<int> tab = ValueNotifier<int>(homeTab);

  /// Category filter for Explore, set by the Home category tiles ("All" = no filter).
  static final ValueNotifier<String> exploreCategory =
      ValueNotifier<String>('All');

  /// A trip to edit: PlanTripScreen fills its form with it ("Edit trip" button).
  static final ValueNotifier<Trip?> tripToEdit = ValueNotifier<Trip?>(null);

  /// Closes any opened pages and shows the requested tab.
  static void goToTab(BuildContext context, int index) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    tab.value = index;
  }
}

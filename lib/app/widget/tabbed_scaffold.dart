import 'package:ecowaste/app/model/navigation_tab.dart';
import 'package:ecowaste/app/widget/offstage_navigator.dart';
import 'package:ecowaste/pages/events/event_listing_page.dart';
import 'package:ecowaste/pages/first_open_page.dart';
import 'package:ecowaste/pages/learn/learn_page.dart';
import 'package:ecowaste/pages/map/map_page.dart';
import 'package:ecowaste/pages/menu_page.dart';
import 'package:ecowaste/theme/light_theme.dart';
import 'package:ecowaste/theme/theme_extension.dart';
import 'package:flutter/material.dart';

import '../../pages/users/leaderboard_page.dart';

class TabbedScaffold extends StatefulWidget {
  const TabbedScaffold({super.key});

  @override
  TabbedScaffoldState createState() => TabbedScaffoldState();
}

class TabbedScaffoldState extends State<TabbedScaffold> {
  late List<NavigationTab> allDestinations;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeTabs();
  }

  void _initializeTabs() {
    allDestinations = <NavigationTab>[
      NavigationTab(icon: Icon(Icons.map), label: 'Map', child: MapPage()),
      NavigationTab(
          icon: Icon(Icons.calendar_today),
          label: 'Events',
          child: EventListingPage()),
      NavigationTab(
          icon: Icon(Icons.leaderboard),
          label: 'Online',
          child: LeaderboardPage()),
      NavigationTab(icon: Icon(Icons.book), label: 'Learn', child: LearnPage()),
      NavigationTab(
          icon: Icon(Icons.person), label: 'Profile', child: MenuPage()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        bottomNavigationBar: _buildNavigationBar(), body: _buildIndexedStack());
  }

  Widget _buildNavigationBar() {
    return Container(
        color: Theme.of(context).appColors.greenishWhite,
        child: SafeArea(
          child: SizedBox(
            height: bottomMenuHeight,
            child: Container(
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(
                  color: baseTheme.appColors.baseBlack.withOpacity(0.1),
                  offset: Offset(0, -10),
                  blurRadius: 10.0,
                  spreadRadius: 0,
                )
              ]),
              child: NavigationBar(
                backgroundColor: Theme.of(context).appColors.greenishWhite,
                selectedIndex: _currentTabIndex,
                onDestinationSelected: _onItemTapped,
                destinations: allDestinations.map<NavigationDestination>(
                  (NavigationTab destination) {
                    return NavigationDestination(
                      icon: destination.icon,
                      label: destination.label,
                    );
                  },
                ).toList(),
              ),
            ),
          ),
        ));
  }

  Widget _buildIndexedStack() {
    return IndexedStack(
      index: _currentTabIndex,
      children: allDestinations.map<OffstageNavigator>(
        (NavigationTab destination) {
          return OffstageNavigator(
            index: allDestinations.indexOf(destination),
            currentTabIndex: _currentTabIndex,
            navigationTab: destination,
          );
        },
      ).toList(),
    );
  }

  void _onItemTapped(int index) {
    if (_currentTabIndex == index) {
      // If the user taps the current tab again, pop to the root of that tab
      var navigatorKey = allDestinations[index].navigatorKey;
      navigatorKey.currentState!.popUntil((route) => route.isFirst);
    } else {
      setState(() {
        _currentTabIndex = index;
      });
    }
  }
}

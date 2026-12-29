// Kadek Rica Cahyani - 2415051026

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../pages/device_feature_page.dart';
import '../providers/course_controller.dart';
import 'course_list_page.dart';
import 'favorites_page.dart';

class ResponsiveShell extends StatefulWidget {
  final Widget homePage;
  final Widget profilePage;

  const ResponsiveShell({
    super.key,
    required this.homePage,
    required this.profilePage,
  });

  @override
  State<ResponsiveShell> createState() => _ResponsiveShellState();
}

class _ResponsiveShellState extends State<ResponsiveShell> {
  int selectedIndex = 0;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      widget.homePage,
      const CourseListPage(),
      const FavoritesPage(),
      widget.profilePage,
      const DeviceFeaturePage(),
    ];
  }

  Widget _favoriteNavIcon({required bool selected, required int count}) {
    return Badge.count(
      count: count,
      isLabelVisible: count > 0,
      child: Icon(selected ? Icons.favorite : Icons.favorite_border),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int favoriteCount = context.watch<CourseController>().favoriteCount;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool expanded = constraints.maxWidth >= 840;

        if (expanded) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => selectedIndex = index);
                  },
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    const NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book),
                      label: Text('Courses'),
                    ),
                    NavigationRailDestination(
                      icon: _favoriteNavIcon(
                        selected: false,
                        count: favoriteCount,
                      ),
                      selectedIcon: _favoriteNavIcon(
                        selected: true,
                        count: favoriteCount,
                      ),
                      label: const Text('Favorit'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Profile'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.camera_alt_outlined),
                      selectedIcon: Icon(Icons.camera_alt),
                      label: Text('Perangkat'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: IndexedStack(index: selectedIndex, children: pages),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: IndexedStack(index: selectedIndex, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              setState(() => selectedIndex = index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Courses',
              ),
              NavigationDestination(
                icon: _favoriteNavIcon(selected: false, count: favoriteCount),
                selectedIcon: _favoriteNavIcon(
                  selected: true,
                  count: favoriteCount,
                ),
                label: 'Favorit',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
              const NavigationDestination(
                icon: Icon(Icons.camera_alt_outlined),
                selectedIcon: Icon(Icons.camera_alt),
                label: 'Perangkat',
              ),
            ],
          ),
        );
      },
    );
  }
}

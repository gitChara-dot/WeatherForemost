import 'package:flutter/material.dart';
import 'package:weather_foremost/features/weather/presentation/pages/cities_page.dart';
import 'package:weather_foremost/features/weather/presentation/pages/home_overview_page.dart';
import 'package:weather_foremost/features/weather/presentation/pages/profile_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 1;

  static const List<Widget> _pages = [
    HomeOverviewPage(),
    CitiesPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _WeatherForemostLogo(),
            SizedBox(width: 10),
            Text(
              'WeatherForemost',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: colorScheme.outlineVariant, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.location_on_outlined),
              activeIcon: Icon(Icons.location_on),
              label: 'Cities',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherForemostLogo extends StatelessWidget {
  const _WeatherForemostLogo();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 30,
      height: 26,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            child: Icon(
              Icons.wb_sunny_outlined,
              size: 18,
              color: Color(0xFFFFC107),
            ),
          ),
          Positioned(
            top: 4,
            left: 6,
            child: Icon(Icons.wb_cloudy, size: 22, color: Colors.black),
          ),
          Positioned(
            top: 4,
            left: 6,
            child: Icon(
              Icons.wb_cloudy_outlined,
              size: 22,
              color: Color(0xFF007AFF),
            ),
          ),
        ],
      ),
    );
  }
}

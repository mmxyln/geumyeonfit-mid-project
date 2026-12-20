import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'smoking_provider.dart';
import 'screens/records_screen.dart';
import 'screens/settings_screen.dart';

import 'screens/home_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/trends_screen.dart';

void main() {
  runApp(ChangeNotifierProvider(create: (_) => SmokingProvider(), child: const GeumyeonFitApp()));
}

class GeumyeonFitApp extends StatelessWidget {
  const GeumyeonFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2E7D5B),
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '금연핏',
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7F8),
        cardTheme: const CardThemeData(
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // STATE: S0 현재 선택된 탭. 로컬 표시 변경만 하며 영구 저장하지 않음.
  int _index = 0;

  static const _screens = [
    HomeScreen(),
    RecordsScreen(),
    TrendsScreen(),
    PlanScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          setState(() => _index = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '오늘',
          ),
          NavigationDestination(icon: Icon(Icons.list_alt), label: '기록'),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: '추세',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag),
            label: '계획',
          ),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: '설정'),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:smart_commute/screens/activity_screen.dart';
import 'package:smart_commute/screens/chat_screen.dart';
import 'package:smart_commute/screens/post_ride_screen.dart';
import 'package:smart_commute/screens/search_ride_screen.dart';
import 'package:smart_commute/theme/app_colors.dart';

class MainAppShell extends StatefulWidget {
  static const String id = 'main_app_shell';
  const MainAppShell({super.key});

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _selectedIndex = 0;
  bool _isInitialized = false;
  final List<Widget> _pages = [
    const SearchRideScreen(), // Index 0
    const PostRideScreen(), // Index 1
    const ChatsScreen(), // Index 2
    const ActivityScreen(),
    // Index 3
  ];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Only set the index from arguments once when the shell is first created
    if (!_isInitialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is int) {
        _selectedIndex = args;
      }
      _isInitialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed, // Keeps all labels visible
        backgroundColor: AppColors.backgroundDark,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textDarkHint,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Find'),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Post',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Activity',
          ),
        ],
      ),
    );
  }
}

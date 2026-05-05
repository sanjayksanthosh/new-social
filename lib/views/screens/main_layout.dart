import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'feed_screen.dart';
import 'search_screen.dart';
import 'add_post_screen.dart';
import 'reels_screen.dart';
import 'profile_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    FeedScreen(),
    SearchScreen(),
    AddPostScreen(),
    ReelsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Important for floating nav
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 25),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.light 
              ? Colors.white.withValues(alpha: 0.9) 
              : Colors.black.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(35),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent, // Use container background
            elevation: 0,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            selectedItemColor: Theme.of(context).colorScheme.primary,
            unselectedItemColor: Colors.grey[400],
            items: const [
              BottomNavigationBarItem(icon: Icon(LucideIcons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(LucideIcons.search), label: 'Search'),
              BottomNavigationBarItem(icon: Icon(LucideIcons.plusCircle, size: 30), label: 'Add'),
              BottomNavigationBarItem(icon: Icon(LucideIcons.play), label: 'Reels'),
              BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: 'Profile'),
            ],
          ),
        ),
      ),
    );
  }
}

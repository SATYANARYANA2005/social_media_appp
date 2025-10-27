import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'feed_screen.dart';
import 'search_page.dart';
import 'notifications_page.dart';
import 'profile_screen.dart';
import 'create_post_page.dart';
import 'custom_bottom_nav_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  final List<Widget> _screens = [
    const FeedScreen(),
    const SearchPage(),
    const CreatePostPage(), // Placeholder for nav logic
    const NotificationsPage(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePostPage()));
      return;
    }
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index > 2 ? index - 1 : index,
      duration: 300.ms,
      curve: Curves.easeInOut,
    );
  }
  
  @override
  Widget build(BuildContext context) {
    // Exclude the placeholder for PageView
    final List<Widget> pageViewScreens = [
      _screens[0],
      _screens[1],
      _screens[3],
      _screens[4],
    ];

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
             // Adjust index for UI state when swiping
            if (index >= 2) {
              _currentIndex = index + 1;
            } else {
              _currentIndex = index;
            }
          });
        },
        children: pageViewScreens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
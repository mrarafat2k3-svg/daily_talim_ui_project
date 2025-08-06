import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/all_talim_screen.dart';
import 'screens/connect_screen.dart';
import 'screens/prayer_time_screen.dart';

void main() => runApp(DailyTalimApp());

class DailyTalimApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Talim',
      theme: ThemeData.dark(),
      home: BottomNavWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class BottomNavWrapper extends StatefulWidget {
  @override
  _BottomNavWrapperState createState() => _BottomNavWrapperState();
}

class _BottomNavWrapperState extends State<BottomNavWrapper> {
  int _selectedIndex = 0;
  static final List<Widget> _pages = [
    HomeScreen(),
    AllTalimScreen(),
    ConnectScreen(),
    PrayerTimeScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.greenAccent,
        unselectedItemColor: Colors.white70,
        backgroundColor: Colors.black,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'All Talim'),
          BottomNavigationBarItem(icon: Icon(Icons.mail), label: 'Connect'),
          BottomNavigationBarItem(icon: Icon(Icons.access_time), label: 'Prayer Time'),
        ],
      ),
    );
  }
}

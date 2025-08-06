import 'package:flutter/material.dart';
import '../widgets/prayer_time_tile.dart';

class PrayerTimeScreen extends StatelessWidget {
  const PrayerTimeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prayer Times')),
      body: ListView(
        children: const [
          PrayerTimeTile(name: 'Fajr', time: '04:30 AM'),
          PrayerTimeTile(name: 'Dhuhr', time: '12:10 PM'),
          PrayerTimeTile(name: 'Asr', time: '03:45 PM'),
          PrayerTimeTile(name: 'Maghrib', time: '06:30 PM'),
          PrayerTimeTile(name: 'Isha', time: '08:00 PM'),
        ],
      ),
    );
  }
}

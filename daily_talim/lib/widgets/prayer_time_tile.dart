import 'package:flutter/material.dart';

class PrayerTimeTile extends StatelessWidget {
  final String name;
  final String time;

  const PrayerTimeTile({super.key, required this.name, required this.time});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.access_time),
      title: Text(name),
      trailing: Text(time),
    );
  }
}

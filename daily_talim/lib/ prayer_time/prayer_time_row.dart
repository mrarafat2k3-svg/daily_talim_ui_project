import 'package:flutter/material.dart';

class PrayerTimeRow extends StatelessWidget {
  final String prayerName;
  final DateTime startTime;
  final DateTime? endTime;
  final IconData icon;

  PrayerTimeRow(this.prayerName, this.startTime, this.endTime, this.icon);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.green.shade900,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white),
                SizedBox(width: 10),
                Text(
                  prayerName,
                  style: TextStyle(
                      color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  prayerName == "সেহরি"
                      ? "শেষ: ${_formatTime(startTime.subtract(Duration(minutes: 1)))}"
                      : "শুরু: ${_formatTime(startTime)}",
                  style: TextStyle(
                      color: Colors.yellowAccent, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                if (prayerName != "সেহরি" && prayerName != "ইফতার")
                  Text(
                    "শেষ: ${_formatTime(endTime!)}",
                    style: TextStyle(
                        color: Colors.yellowAccent, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return "${time.hour % 12 == 0 ? 12 : time.hour % 12}:${time.minute.toString().padLeft(2, '0')} ${time.hour >= 12 ? 'PM' : 'AM'}";
  }
}

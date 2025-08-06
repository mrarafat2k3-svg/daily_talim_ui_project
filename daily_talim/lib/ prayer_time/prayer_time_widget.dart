import 'package:flutter/material.dart';
import 'prayer_time_row.dart';
import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart'; // Ensure you import this

class PrayerTimeWidget extends StatelessWidget {
  final PrayerTimes prayerTimes;

  PrayerTimeWidget({required this.prayerTimes});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          PrayerTimeRow("ফজর", prayerTimes.fajr, prayerTimes.sunrise.subtract(Duration(minutes: 1)), Icons.wb_twilight),
          PrayerTimeRow("যোহর", prayerTimes.dhuhr, prayerTimes.asr.subtract(Duration(minutes: 1)), Icons.wb_sunny),
          PrayerTimeRow("আসর", prayerTimes.asr, prayerTimes.maghrib.subtract(Duration(minutes: 1)), Icons.cloud),
          PrayerTimeRow("মাগরিব", prayerTimes.maghrib, prayerTimes.isha.subtract(Duration(minutes: 1)), Icons.nightlight_round),
          PrayerTimeRow("ইশা", prayerTimes.isha,
          DateTime(prayerTimes.isha.year, prayerTimes.isha.month, prayerTimes.isha.day,
              23, // ১১ PM
              59, // ৫৯ মিনিট
            ),
            Icons.dark_mode,
          ),

          PrayerTimeRow("সেহরি", prayerTimes.fajr.subtract(Duration(minutes: 1)), prayerTimes.fajr, Icons.free_breakfast),
          PrayerTimeRow("ইফতার", prayerTimes.maghrib, prayerTimes.maghrib, Icons.fastfood),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}


//
// import 'package:intl/intl.dart';
//
// void printPrayerTimes(PrayerTimes prayerTimes) {
//   final df = DateFormat.jm(); // 12-hour format with AM/PM
//
//   print('🕌 আজকের নামাজের সময়সূচি');
//   print('----------------------------');
//   print('সেহরি শেষ:\t\t${df.format(prayerTimes.fajr.subtract(Duration(minutes: 1)))}');
//   print('ফজর শুরু:\t\t${df.format(prayerTimes.fajr)}');
//   print('ফজর শেষ:\t\t${df.format(prayerTimes.sunrise.subtract(Duration(minutes: 1)))}');
//   print('সূর্যোদয়:\t\t${df.format(prayerTimes.sunrise)}');
//   print('যোহর শুরু:\t\t${df.format(prayerTimes.dhuhr)}');
//   print('যোহর শেষ:\t\t${df.format(prayerTimes.asr.subtract(Duration(minutes: 1)))}');
//   print('আসর শুরু:\t\t${df.format(prayerTimes.asr)}');
//   print('আসর শেষ:\t\t${df.format(prayerTimes.maghrib.subtract(Duration(minutes: 1)))}');
//   print('মাগরিব / ইফতার:\t${df.format(prayerTimes.maghrib)}');
//   print('ইশা শুরু:\t\t${df.format(prayerTimes.isha)}');
//   print('ইশা শেষ:\t\t১১:৫৯ PM');
// }

import 'package:flutter/material.dart'; // Flutter এর মেটেরিয়াল প্যাকেজ
import 'package:geolocator/geolocator.dart'; // লোকেশন প্যাকেজ
import 'package:permission_handler/permission_handler.dart'; // পারমিশন হ্যান্ডলিং প্যাকেজ
import 'package:adhan/adhan.dart'; // নামাজের সময় প্যাকেজ
import '../ prayer_time/prayer_time_widget.dart';



class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  _AddPageState createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  Coordinates? coordinates;
  late CalculationParameters params;
  PrayerTimes? prayerTimes;

  @override
  void initState() {
    super.initState();
    _getLocationAndCalculateTimes();
  }

  // লোকেশন বের করে নামাজের সময় বের করা
  Future<void> _getLocationAndCalculateTimes() async {
    var status = await Permission.location.request();
    if (status.isGranted) {
      try {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        setState(() {
          coordinates = Coordinates(position.latitude, position.longitude);
          params = CalculationMethod.muslim_world_league.getParameters();
          prayerTimes = PrayerTimes.today(coordinates!, params);
        });
      } catch (e) {
        print("লোকেশন বা নামাজের সময় আনতে সমস্যা হয়েছে: $e");
        setState(() {
          coordinates = null;
          prayerTimes = null;
        });
      }
    } else {
      print("লোকেশন পারমিশন দেওয়া হয়নি");
      setState(() {
        coordinates = null;
        prayerTimes = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(" নামাজের সময়সূচি"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (coordinates == null || prayerTimes == null) {
      return Center(child: CircularProgressIndicator());
    } else {
     return SingleChildScrollView(
       child: PrayerTimeWidget(prayerTimes: prayerTimes!),
     );
    }
  }
}
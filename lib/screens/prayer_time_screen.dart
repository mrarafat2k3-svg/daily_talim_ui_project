import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;

class PrayerTiming {
  final Map<String, String> timings;

  PrayerTiming({required this.timings});

  factory PrayerTiming.fromJson(Map<String, dynamic> json) {
    final timings = json['data']['timings'];
    return PrayerTiming(timings: {
      'Fajr': timings['Fajr'],
      'Dhuhr': timings['Dhuhr'],
      'Asr': timings['Asr'],
      'Maghrib': timings['Maghrib'],
      'Isha': timings['Isha'],
      'Sunrise': timings['Sunrise'],
    });
  }
}

Future<String> getCurrentCity() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('Location services are disabled.');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception('Location permissions are denied');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception('Location permissions are permanently denied');
  }

  Position position = await Geolocator.getCurrentPosition();
  List<Placemark> placemarks =
  await placemarkFromCoordinates(position.latitude, position.longitude);
  return placemarks.first.locality ?? "Dhaka";
}

Future<PrayerTiming> fetchPrayerTime(String city) async {
  final url = Uri.parse(
      'https://api.aladhan.com/v1/timingsByCity?city=$city&country=Bangladesh&method=2');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    return PrayerTiming.fromJson(json.decode(response.body));
  } else {
    throw Exception('Failed to load prayer times');
  }
}

String convertTo12HourFormat(String time24h) {
  try {
    final parts = time24h.split(':');
    int hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12 == 0 ? 12 : hour % 12;
    return '$hour:$minute $period';
  } catch (_) {
    return time24h;
  }
}

class PrayerTimeScreen extends StatefulWidget {
  const PrayerTimeScreen({super.key});

  @override
  State<PrayerTimeScreen> createState() => _PrayerTimeScreenState();
}

class _PrayerTimeScreenState extends State<PrayerTimeScreen> {
  late Future<PrayerTiming> prayerTimeFuture;
  String selectedCity = 'Dhaka';
  bool isLoadingLocation = false;

  final List<String> cities = ['Dhaka', 'Sylhet', 'Chittagong', 'Rajshahi'];

  @override
  void initState() {
    super.initState();
    prayerTimeFuture = fetchPrayerTime(selectedCity);
  }

  void onCityChanged(String? newCity) {
    if (newCity != null) {
      setState(() {
        selectedCity = newCity;
        prayerTimeFuture = fetchPrayerTime(selectedCity);
      });
    }
  }

  void detectLocation() async {
    setState(() {
      isLoadingLocation = true;
    });
    try {
      String city = await getCurrentCity();
      setState(() {
        selectedCity = city;
        prayerTimeFuture = fetchPrayerTime(city);
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Location Error: $e")));
    } finally {
      setState(() {
        isLoadingLocation = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Prayer Times - $selectedCity'),
        actions: [
          IconButton(
            icon: isLoadingLocation
                ? const CircularProgressIndicator(color: Colors.white)
                : const Icon(Icons.my_location),
            onPressed: isLoadingLocation ? null : detectLocation,
          )
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueGrey.shade900, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: DropdownButton<String>(
                dropdownColor: Colors.teal.shade700,
                value: selectedCity,
                icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
                underline: Container(height: 2, color: Colors.teal),
                onChanged: onCityChanged,
                items: cities
                    .map((city) => DropdownMenuItem(
                  value: city,
                  child: Text(city),
                ))
                    .toList(),
              ),
            ),
            Expanded(
              child: FutureBuilder<PrayerTiming>(
                future: prayerTimeFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text('Error: ${snapshot.error}',
                          style: const TextStyle(color: Colors.white)),
                    );
                  } else if (!snapshot.hasData) {
                    return const Center(child: Text('No data found'));
                  }

                  final t = snapshot.data!.timings;

                  final List<Map<String, String>> times = [
                    {
                      'name': 'Fajr',
                      'start': convertTo12HourFormat(t['Fajr']!),
                      'end': convertTo12HourFormat(t['Sunrise']!)
                    },
                    {
                      'name': 'Dhuhr',
                      'start': convertTo12HourFormat(t['Dhuhr']!),
                      'end': convertTo12HourFormat(t['Asr']!)
                    },
                    {
                      'name': 'Asr',
                      'start': convertTo12HourFormat(t['Asr']!),
                      'end': convertTo12HourFormat(t['Maghrib']!)
                    },
                    {
                      'name': 'Maghrib',
                      'start': convertTo12HourFormat(t['Maghrib']!),
                      'end': convertTo12HourFormat(t['Isha']!)
                    },
                    {
                      'name': 'Isha',
                      'start': convertTo12HourFormat(t['Isha']!),
                      'end': convertTo12HourFormat(t['Fajr']!)
                    },
                  ];

                  return ListView.builder(
                    itemCount: times.length,
                    itemBuilder: (context, index) {
                      final item = times[index];
                      return Card(
                        margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        color: Colors.teal.shade700,
                        child: ListTile(
                          title: Text(
                            item['name']!,
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Start: ${item['start']}  |  End: ${item['end']}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

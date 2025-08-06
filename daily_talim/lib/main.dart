import 'package:daily_talim/screens/home_activity/home_activity.dart';
import "package:flutter/material.dart";
import 'dart:convert';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';  // Hive এর জন্য দরকার


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // যদি আপনি Hive বা অন্য কোনো ডেটাবেস ব্যবহার করেন তবে ইনিশিয়ালাইজ করুন
  // await Hive.initFlutter();
  // await Hive.openBox('hadithBox');
  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path); //  Hive ইনিশিয়ালাইজ করা বাধ্যতামূলক

  // 1 সেকেন্ড ডিলেয়েড করে স্প্ল্যাশ স্ক্রীন বন্ধ হবে
  await Future.delayed(Duration(seconds: 0));
  FlutterNativeSplash.remove();  // স্প্ল্যাশ স্ক্রীন বন্ধ হবে

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(primarySwatch: Colors.green),
      debugShowCheckedModeBanner: false,
      home: const HomeActivity(),
    );
  }
}
// About Page
class Setting extends StatelessWidget {
  const Setting({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("setting")),
      body: const Center(
        child: Text(
          "ডেইলি তালিম app provides daily Hadith in multiple languages.",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}

// API Base URL
const String base = "https://dailytalim.cpik.ac.bd/";

// JSON Parsing
TodaysHadith todaysHadithFromJson(String str) {
  final jsonData = json.decode(str);
  return TodaysHadith.fromJson(jsonData);
}

// Model Classes
class TodaysHadith {
  final TodaysHadithClass todaysHadith;

  TodaysHadith({required this.todaysHadith});

  factory TodaysHadith.fromJson(Map<String, dynamic> json) {
    return TodaysHadith(
      todaysHadith: TodaysHadithClass.fromJson(json["todaysHadith"]),
    );
  }
}


class TodaysHadithClass {
  final String ar;
  final String bn;
  final String? en;

  TodaysHadithClass({
    required this.ar,
    required this.bn,
    this.en,
  });

  factory TodaysHadithClass.fromJson(Map<String, dynamic> json) {
    return TodaysHadithClass(
      ar: json["ar"] ?? "",
      bn: json["bn"] ?? "",
      en: json["en"],
    );
  }
}




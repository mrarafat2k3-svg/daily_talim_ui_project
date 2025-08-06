import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'hadith_details_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path); //Hive ইনিশিয়ালাইজ করা বাধ্যতামূলক
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hadith App',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const AllHadithPage(),
    );
  }
}

class AllHadithPage extends StatefulWidget {
  const AllHadithPage({Key? key}) : super(key: key);

  @override
  _AllHadithPageState createState() => _AllHadithPageState();
}

class _AllHadithPageState extends State<AllHadithPage> {
  final String baseUrl = "https://dailytalim.cpik.ac.bd";
  List<Hadiths> hadithList = [];
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    loadFromLocal(); // প্রথমে লোকাল ডাটা লোড করো
    fetchHadiths();  // তারপর API থেকে নতুন ডাটা আনো
  }

  // API থেকে ডাটা ফেচ করা
  Future<void> fetchHadiths() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    // ইন্টারনেট না থাকলে লোকাল ডাটা লোড করো
    if (connectivityResult == ConnectivityResult.none) {
      setState(() {
        errorMessage = "⚠️ ইন্টারনেট সংযোগ নেই, লোকাল ডাটা দেখানো হচ্ছে...";
      });
      await loadFromLocal();
      return;
    }

    Uri url = Uri.parse("$baseUrl/hadiths");
    try {
      var response = await http.get(url);
      if (response.statusCode == 200) {
        List<Hadiths> fetchedHadiths = hadithsFromJson(response.body);
        setState(() {
          hadithList = fetchedHadiths;
          errorMessage = ""; // সফল হলে কোনো ত্রুটি দেখাবে না
        });
        await saveToLocal(response.body);
      } else {
        throw Exception("সার্ভার থেকে ডাটা পাওয়া যায়নি");
      }
    } catch (e) {
      setState(() {
        errorMessage = "⚠️ সার্ভার থেকে ডাটা আনতে সমস্যা হয়েছে!";
      });
      await loadFromLocal(); // যদি API ব্যর্থ হয়, লোকাল ডাটা দেখাবে
    }
  }

  // লোকাল স্টোরেজে API ডাটা সংরক্ষণ করা
  Future<void> saveToLocal(String data) async {
    var box = await Hive.openBox('hadithBox');
    await box.put('hadithData', data);
    print("📂 ডাটা লোকাল স্টোরেজে সংরক্ষণ করা হয়েছে!"); // Debugging
  }

  // লোকাল স্টোরেজ থেকে হাদিস লোড করা
  Future<void> loadFromLocal() async {
    var box = await Hive.openBox('hadithBox');
    var data = box.get('hadithData');

    print("📂 লোকাল স্টোরেজ থেকে ডাটা পাওয়া গেছে: $data"); // Debugging

    if (data != null) {
      List<Hadiths> localHadiths = hadithsFromJson(data);
      setState(() {
        hadithList = localHadiths;
        errorMessage = ""; // লোকাল ডাটা লোড হলে, এরর মেসেজ রিসেট
      });
    } else {
      setState(() {
        errorMessage = "⚠️ ইন্টারনেট নেই এবং লোকাল ডাটাও পাওয়া যায়নি!";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("কিতাব সমূহ"),
        backgroundColor: const Color(0xFF16dd56),
      ),
      body: hadithList.isEmpty
          ? Center(
        child: errorMessage.isNotEmpty
            ? Text(
          errorMessage,
          style: const TextStyle(color: Colors.red, fontSize: 16),
        )
            : const CircularProgressIndicator(),
      )
          : ListView.builder(
        itemCount: hadithList.length,
        itemBuilder: (context, index) {
          int totalHadiths = hadithList[index]
              .chapters
              .fold(0, (sum, chapter) => sum + chapter.hadiths.length);

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  spreadRadius: 2,
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListTile(
              title: Text(
                hadithList[index].name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              subtitle: Text(
                "মোট হাদীস: $totalHadiths",
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        HadithDetailsPage(hadith: hadithList[index].toJson()),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// JSON থেকে Hadiths ডাটা পার্স করা
List<Hadiths> hadithsFromJson(String str) =>
    List<Hadiths>.from(json.decode(str).map((x) => Hadiths.fromJson(x)));

class Hadiths {
  int id;
  String name;
  List<Chapter> chapters;

  Hadiths({required this.id, required this.name, required this.chapters});

  factory Hadiths.fromJson(Map<String, dynamic> json) => Hadiths(
    id: json["id"],
    name: json["name"],
    chapters: List<Chapter>.from(json["chapters"].map((x) => Chapter.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "chapters": List<dynamic>.from(chapters.map((x) => x.toJson())),
  };
}

class Chapter {
  int id;
  int kitabId;
  String name;
  List<Hadith> hadiths;

  Chapter({required this.id, required this.kitabId, required this.name, required this.hadiths});

  factory Chapter.fromJson(Map<String, dynamic> json) => Chapter(
    id: json["id"],
    kitabId: json["kitab_id"],
    name: json["name"],
    hadiths: List<Hadith>.from(json["hadiths"].map((x) => Hadith.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "kitab_id": kitabId,
    "name": name,
    "hadiths": List<dynamic>.from(hadiths.map((x) => x.toJson())),
  };
}

class Hadith {
  int id;
  int chapterId;
  String ar;
  String bn;
  String? en;

  Hadith({required this.id, required this.chapterId, required this.ar, required this.bn, this.en});

  factory Hadith.fromJson(Map<String, dynamic> json) => Hadith(
    id: json["id"],
    chapterId: json["chapter_id"],
    ar: json["ar"] ?? "",
    bn: json["bn"] ?? "",
    en: json["en"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "chapter_id": chapterId,
    "ar": ar,
    "bn": bn,
    "en": en ?? "",
  };
}


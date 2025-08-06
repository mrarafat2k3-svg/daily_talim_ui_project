
// API Base URL
import 'dart:convert';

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

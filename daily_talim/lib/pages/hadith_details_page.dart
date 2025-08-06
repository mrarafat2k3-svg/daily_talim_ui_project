import 'package:flutter/material.dart';
import 'hadith_chapter_page.dart';

class HadithDetailsPage extends StatelessWidget {
  final Map<String, dynamic> hadith;

  const HadithDetailsPage({Key? key, required this.hadith}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(hadith["name"] ?? "হাদিসের বিস্তারিত"),
        backgroundColor: const Color(0xFF16dd56),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: hadith["chapters"] == null || hadith["chapters"].isEmpty
              ? const Center(child: CircularProgressIndicator()) // লোডিং ইন্ডিকেটর
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: hadith["chapters"]?.length ?? 0,
                  itemBuilder: (context, index) {
                    final chapter = hadith["chapters"][index];

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text(
                          chapter["name"] ?? "কোনো টাইটেল নেই",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Text(
                          "হাদিস সংখ্যা: ${chapter["hadiths"]?.length ?? 0}",
                          style:
                          const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  HadithChapterPage(chapter: chapter),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


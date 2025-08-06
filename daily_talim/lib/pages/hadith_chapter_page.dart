import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

class HadithChapterPage extends StatefulWidget {
  final Map<String, dynamic> chapter;

  const HadithChapterPage({Key? key, required this.chapter}) : super(key: key);

  @override
  _HadithChapterPageState createState() => _HadithChapterPageState();
}

class _HadithChapterPageState extends State<HadithChapterPage> {
  ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        scrollbarTheme: ScrollbarThemeData(
          thumbColor: MaterialStateProperty.all(Color(0xFF16dd56),), // Set thumb color to red
          thickness: MaterialStateProperty.all(10.0), // Thicker scrollbar (8.0)

        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.chapter["name"] ?? "অধ্যায়ের বিস্তারিত"),
          backgroundColor: const Color(0xFF16dd56),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: widget.chapter["hadiths"] == null || widget.chapter["hadiths"].isEmpty
                ? const Center(child: CircularProgressIndicator()) // লোডিং ইন্ডিকেটর
                : Scrollbar(
              controller: _scrollController,
              thumbVisibility: true, // স্ক্রল বার সবসময় দেখা যাবে
              interactive: true, // আঙুল দিয়ে টানলে স্ক্রল হবে
              child: ListView.builder(
                controller: _scrollController,
                shrinkWrap: false, // স্ক্রল ঠিকভাবে কাজ করবে
                itemCount: widget.chapter["hadiths"]?.length ?? 0,
                itemBuilder: (context, index) {
                  final hadith = widget.chapter["hadiths"][index];
                  int pageNumber = index + 1; // প্রত্যেক হাদিসের পেজ নম্বর

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Arabic text (Right-to-left)
                          if (hadith["ar"] != null)
                            Html(
                              data: "<p style='text-align:right; font-size: 23px; font-weight: bold; color: black;'>${hadith["ar"]}</p>",
                              style: {
                                "p": Style(
                                  fontSize: FontSize(20.0),
                                  color: Colors.black87,
                                ),
                              },
                            ),
                          const SizedBox(height: 8),

                          // Bengali text
                          Html(
                            data: "<p style='font-size: 16px; color: black87;'>${hadith["bn"] ?? "কোনো হাদিস নেই"}</p>",
                            style: {
                              "p": Style(
                                fontSize: FontSize(16.0),
                                color: Colors.black87,
                              ),
                            },
                          ),
                          const SizedBox(height: 8),

                          // Page Number
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Page: $pageNumber',
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}



import 'package:flutter/material.dart';

class AllTalimScreen extends StatelessWidget {
  final List<Map<String, String>> dummyTalimList = List.generate(
    10,
        (index) => {
          'arabic':
          'يَا أَيُّهَا النَّاسُ اتَّقُوا رَبَّكُمُ الَّذِي خَلَقَكُم مِّن نَّفْسٍ وَاحِدَةٍ وَخَلَقَ مِنْهَا زَوْجَهَا وَبَثَّ مِنْهُمَا رِجَالًا كَثِيرًا وَنِسَاءً ۚ وَاتَّقُوا اللَّهَ الَّذِي تَسَاءَلُونَ بِهِ وَالْأَرْحَامَ ۚ إِنَّ اللَّهَ كَانَ عَلَيْكُمْ رَقِيبًا',
          'bengali':
          'হে মানবজাতি! তোমাদের পালনকর্তাকে ভয় কর, যিনি তোমাদেরকে এক প্রাণ থেকে সৃষ্টি করেছেন, তারপর তা থেকে তার সঙ্গিনীকে সৃষ্টি করেছেন এবং উভয় থেকে বহু নর ও নারী ছড়িয়ে দিয়েছেন। আর আল্লাহকে ভয় কর, যাঁর নাম নিয়ে তোমরা একে অপরের নিকট চাও এবং আত্মীয়তার সম্পর্ক রক্ষা কর। নিশ্চয়ই আল্লাহ তোমাদের উপর সদা তত্ত্বাবধায়ক।',
          'english':
          ' mankind, fear your Lord, who created you from one soul and created from it its mate and dispersed from both of them many men and women. And fear Allah, through whom you ask one another, and the wombs. Indeed Allah is ever, over you, an Observer.',
    },
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Talim')),
      body: ListView.builder(
        itemCount: dummyTalimList.length,
        itemBuilder: (context, index) {
          final item = dummyTalimList[index];
          return Container(
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade800,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Arabic: ${item['arabic']}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'Bengali: ${item['bengali']}',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 10),
                Text(
                  'English: ${item['english']}',
                  style: const TextStyle(
                      color: Colors.white70, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

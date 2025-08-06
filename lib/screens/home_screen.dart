import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ডেইলি তালিম'),
        backgroundColor: Colors.green,
        actions: [
          IconButton(icon: Icon(Icons.search), onPressed: () {}),
          IconButton(icon: Icon(Icons.settings), onPressed: () {}),
        ],
      ),
      drawer: Drawer(),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade900,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('★ আজকের তালিম', style: TextStyle(color: Colors.greenAccent, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Text(
                ' Arabic:    يَا أَيُّهَا النَّاسُ اتَّقُوا رَبَّكُمُ الَّذِي خَلَقَكُم مِّن نَّفْسٍ وَاحِدَةٍ وَخَلَقَ مِنْهَا زَوْجَهَا وَبَثَّ مِنْهُمَا رِجَالًا كَثِيرًا وَنِسَاءً ۚ وَاتَّقُوا اللَّهَ الَّذِي تَسَاءَلُونَ ِ',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold , ),
              ),
              const SizedBox(height: 20),
              Text(
                'Bengali: হে মানবজাতি! তোমাদের পালনকর্তাকে ভয় কর, যিনি তোমাদেরকে একটি প্রাণ থেকে সৃষ্টি করেছেন, এবং সেখান থেকে তার সঙ্গিনীকে সৃষ্টি করেছেন এবং তাদের উভয় থেকে বহু পুরুষ ও নারী ছড়িয়ে দিয়েছেন। আর আল্লাহকে ভয় কর, যার মাধ্যমে তোমরা একে অপরের কাছে প্রার্থনা করো এবং আত্মীয়তার সম্পর্কের ব্যাপারে সচেতন থাকো। নিশ্চয়ই আল্লাহ তোমাদের উপর সদা পর্যবেক্ষণকারী।',
                style: TextStyle(color: Colors.white70, fontSize: 20, ),
              ),
              const SizedBox(height: 18),
              Text(
                'English: O mankind, fear your Lord, who created you from one soul and created from it its mate and dispersed from both of them many men and women. And fear Allah, through whom you ask one another, and the wombs. Indeed Allah is ever, over you, an Observer',
                style: TextStyle(color: Colors.white70 , fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.bottomCenter,
                child: Text("(Instance of 'TodaysHadithClass')", style: TextStyle(color: Colors.greenAccent)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

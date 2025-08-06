import 'package:flutter/material.dart';
import '../widgets/talim_card.dart';
import '../data/dummy_talim_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Talim')),
      body: ListView.builder(
        itemCount: dummyTalimList.length,
        itemBuilder: (context, index) {
          return TalimCard(talim: dummyTalimList[index]);
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../widgets/talim_card.dart';
import '../data/dummy_talim_list.dart';

class AllTalimScreen extends StatelessWidget {
  const AllTalimScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Talim')),
      body: ListView.builder(
        itemCount: dummyTalimList.length,
        itemBuilder: (context, index) {
          return TalimCard(talim: dummyTalimList[index]);
        },
      ),
    );
  }
}

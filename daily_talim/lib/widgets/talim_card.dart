import 'package:flutter/material.dart';
import '../models/talim.dart';

class TalimCard extends StatelessWidget {
  final Talim talim;
  const TalimCard({super.key, required this.talim});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(talim.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(talim.description),
          ],
        ),
      ),
    );
  }
}

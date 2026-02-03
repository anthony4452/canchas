import 'package:flutter/material.dart';

class OccupancyProgress extends StatelessWidget {
  final double percentage;

  const OccupancyProgress({super.key, required this.percentage});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ocupación de Canchas',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: percentage),
            const SizedBox(height: 8),
            Text('${(percentage * 100).toInt()}% ocupadas'),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'home_card.dart';

class WeightCard extends StatelessWidget {
  const WeightCard({super.key, required this.weightGram, required this.date});

  final int weightGram;
  final String date;

  @override
  Widget build(BuildContext context) {
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Berat badan terakhir', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$weightGram',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const WidgetSpan(child: SizedBox(width: 6)),
                TextSpan(
                  text: 'gram',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(date, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

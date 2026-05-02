import 'package:flutter/material.dart';
import '../models/prediction_model.dart';

class RecommendationCard extends StatelessWidget {
  final ClinicalRecommendation recommendation;
  const RecommendationCard({super.key, required this.recommendation});

  Color get _priorityColor {
    switch (recommendation.priority) {
      case RecommendationPriority.immediate: return const Color(0xFFFF4444);
      case RecommendationPriority.urgent: return const Color(0xFFFF6B35);
      case RecommendationPriority.routine: return const Color(0xFF00F0FF);
      case RecommendationPriority.preventive: return const Color(0xFF00FF9F);
    }
  }

  String get _priorityLabel {
    switch (recommendation.priority) {
      case RecommendationPriority.immediate: return 'IMMEDIATE';
      case RecommendationPriority.urgent: return 'URGENT';
      case RecommendationPriority.routine: return 'ROUTINE';
      case RecommendationPriority.preventive: return 'PREVENTIVE';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF112233),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Text(
                  _priorityLabel,
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Level ${recommendation.evidenceLevel}',
                  style: const TextStyle(fontSize: 10, color: Color(0xFF6B8FA8)),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 12, color: Color(0xFF6B8FA8)),
                  const SizedBox(width: 4),
                  Text(
                    recommendation.timeframe,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF6B8FA8)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            recommendation.title,
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            recommendation.description,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withOpacity(0.6),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}


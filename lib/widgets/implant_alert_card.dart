import 'package:flutter/material.dart';
import '../models/implant_model.dart';

class ImplantAlertCard extends StatelessWidget {
  final Implant implant;
  final VoidCallback onTap;

  const ImplantAlertCard({super.key, required this.implant, required this.onTap});

  Color get _color {
    switch (implant.currentStatus) {
      case ImplantStatus.critical: return const Color(0xFFFF4444);
      case ImplantStatus.atRisk: return const Color(0xFFFF6B35);
      default: return const Color(0xFFFFD700);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF112233),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            // Pulsing dot
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 6, spreadRadius: 2)],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tooth #${implant.position.toothNumber}',
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${implant.brand} · ${implant.monthsSincePlacement}mo',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B8FA8)),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(implant.riskScore * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  implant.statusLabel,
                  style: TextStyle(fontSize: 10, color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


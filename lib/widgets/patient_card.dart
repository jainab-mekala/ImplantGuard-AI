import 'package:flutter/material.dart';
import '../models/patient_model.dart';

class PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const PatientCard({super.key, required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF112233),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF1A3A50)),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0A2540),
                border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.3)),
              ),
              child: Center(
                child: Text(
                  patient.firstName.isNotEmpty
                      ? patient.firstName[0].toUpperCase()
                      : 'P',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF00F0FF),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.fullName,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${patient.age} yrs · ${patient.implantIds.length} implant(s)',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B8FA8)),
                  ),
                ],
              ),
            ),
            // Risk indicators
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (patient.smokingStatus == SmokingStatus.currentSmoker)
                  _RiskBadge(label: 'Smoker', color: const Color(0xFFFF6B35)),
                if (patient.medicalConditions
                    .any((c) => c.toLowerCase().contains('diabet')))
                  _RiskBadge(label: 'DM', color: const Color(0xFFFFD700)),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: Color(0xFF3D5A6E), size: 20),
          ],
        ),
      ),
    );
  }
}

class _RiskBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _RiskBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 3),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(label, style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.w700)),
    );
  }
}


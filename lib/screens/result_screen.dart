import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/prediction_result.dart';
import '../widgets/glass_container.dart';
import '../widgets/gradient_button.dart';

class ResultScreen extends StatelessWidget {
  final PredictionResult result;
  const ResultScreen({super.key, required this.result});

  Color get _riskColor {
    if (result.riskLevel.toLowerCase().contains("low")) return const Color(0xFF00FF9F);
    if (result.riskLevel.toLowerCase().contains("moderate")) return const Color(0xFFFFD700);
    return const Color(0xFFFF4444);
  }

  @override
  Widget build(BuildContext context) {
    final color = _riskColor;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D0720), Color(0xFF1A0D3A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white24),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    Text(
                      'DIAGNOSTIC REPORT',
                      style: GoogleFonts.outfit(
                        color: Colors.white.withOpacity(0.3),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 220,
                              height: 220,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(color: color.withOpacity(0.15), blurRadius: 60, spreadRadius: 10),
                                ],
                              ),
                            ),
                            GlassContainer(
                              width: 180,
                              height: 180,
                              borderRadius: 90,
                              opacity: 0.1,
                              border: Border.all(color: color.withOpacity(0.3), width: 3),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "${result.score}",
                                    style: GoogleFonts.outfit(
                                      fontSize: 56,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: -2,
                                    ),
                                  ),
                                  Text(
                                    "RISK SCORE",
                                    style: GoogleFonts.outfit(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: color,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 48),
                      GlassContainer(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        color: color,
                        opacity: 0.1,
                        borderRadius: 30,
                        border: Border.all(color: color.withOpacity(0.4), width: 2),
                        child: Text(
                          result.riskLevel.toUpperCase(),
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: color,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      GlassContainer(
                        padding: const EdgeInsets.all(24),
                        opacity: 0.05,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.info_outline_rounded, color: Color(0xFF00F0FF), size: 20),
                                const SizedBox(width: 12),
                                Text(
                                  'CLINICAL INSIGHT',
                                  style: GoogleFonts.outfit(
                                    color: const Color(0xFF00F0FF),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              result.message,
                              textAlign: TextAlign.left,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                color: Colors.white.withOpacity(0.7),
                                height: 1.6,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 60),
                      GradientButton(
                        text: 'VIEW CLINICAL PROTOCOLS',
                        onPressed: () => context.push('/suggestions'),
                        icon: Icons.lightbulb_outline_rounded,
                      ),
                      const SizedBox(height: 16),
                      GradientButton(
                        text: 'ACKNOWLEDGE & CLOSE',
                        onPressed: () => Navigator.pop(context),
                        icon: Icons.check_circle_outline_rounded,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'This analysis is AI-generated and should be reviewed by a clinical professional.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.2),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

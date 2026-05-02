import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/gradient_button.dart';

/// Extension to add Flutter-like opacity support to PdfColor
extension PdfColorExtension on PdfColor {
  PdfColor withOpacity(double opacity) {
    return PdfColor(red, green, blue, opacity);
  }
}

class ReportDetailScreen extends StatelessWidget {
  final Map<String, dynamic> report;
  const ReportDetailScreen({super.key, required this.report});

  Future<void> _generatePdf(BuildContext context) async {
    final pdf = pw.Document();
    final date = DateTime.tryParse(report['date'] ?? '') ?? DateTime.now();
    final score = (report['score'] as num?)?.toDouble() ?? 0.0;
    final condition =
        report['condition']?.toString().toUpperCase() ?? 'UNKNOWN';

    // Premium Invitation Palette
    final midnightBlue = PdfColor.fromInt(0xFF0A0E21);
    final royalGold = PdfColor.fromInt(0xFFD4AF37);
    final softGold = PdfColor.fromInt(0xFFC5A028);
    final offWhite = PdfColor.fromInt(0xFFF8F8F8);

    // Load Premium Fonts
    final playfair = await PdfGoogleFonts.playfairDisplayBold();
    final playfairItalic = await PdfGoogleFonts.playfairDisplayItalic();
    final montserrat = await PdfGoogleFonts.montserratRegular();
    final montserratBold = await PdfGoogleFonts.montserratBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          return pw.Stack(
            children: [
              // 1. BACKGROUND
              pw.Container(color: midnightBlue),

              // 2. OUTER DECORATIVE BORDER (GOLD)
              pw.Padding(
                padding: const pw.EdgeInsets.all(20),
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: royalGold, width: 2),
                  ),
                ),
              ),

              // 3. INNER DECORATIVE BORDER (THIN GOLD)
              pw.Padding(
                padding: const pw.EdgeInsets.all(35),
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: softGold, width: 0.5),
                  ),
                ),
              ),

              // 4. ORNATE CORNERS
              pw.Positioned(top: 25, left: 25, child: _buildOrnateCorner(royalGold, 0)),
              pw.Positioned(top: 25, right: 25, child: _buildOrnateCorner(royalGold, 1)),
              pw.Positioned(bottom: 25, left: 25, child: _buildOrnateCorner(royalGold, 3)),
              pw.Positioned(bottom: 25, right: 25, child: _buildOrnateCorner(royalGold, 2)),

              // 5. MAIN CONTENT
              pw.Center(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 80, vertical: 60),
                  child: pw.Column(
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      // TITLE SECTION
                      pw.Text('ImplantGuard AI',
                          style: pw.TextStyle(
                              font: playfair,
                              fontSize: 32,
                              color: royalGold,
                              letterSpacing: 2)),
                      pw.SizedBox(height: 8),
                      pw.Container(
                        height: 1,
                        width: 100,
                        color: softGold,
                      ),
                      pw.SizedBox(height: 12),
                      pw.Text('PREMIUM DIAGNOSTIC ANALYSIS',
                          style: pw.TextStyle(
                              font: montserrat,
                              fontSize: 8,
                              color: offWhite.withOpacity(0.6),
                              letterSpacing: 4)),
                      
                      pw.SizedBox(height: 50),

                      // THE "INVITATION" TO RESULTS
                      pw.Text('This certificate confirms the neural analysis of',
                          style: pw.TextStyle(
                              font: playfairItalic,
                              fontSize: 14,
                              color: offWhite)),
                      pw.SizedBox(height: 15),
                      pw.Text('IMPLANT STABILITY & RISK',
                          style: pw.TextStyle(
                              font: montserratBold,
                              fontSize: 20,
                              color: royalGold,
                              letterSpacing: 1)),

                      pw.SizedBox(height: 40),

                      // SCORE CIRCLE / HIGHLIGHT
                      pw.Container(
                        padding: const pw.EdgeInsets.all(20),
                        decoration: pw.BoxDecoration(
                          shape: pw.BoxShape.circle,
                          border: pw.Border.all(color: royalGold, width: 1),
                        ),
                        child: pw.Column(
                          mainAxisSize: pw.MainAxisSize.min,
                          children: [
                            pw.Text('${(score * 100).toStringAsFixed(1)}%',
                                style: pw.TextStyle(
                                    font: playfair,
                                    fontSize: 36,
                                    color: offWhite)),
                            pw.Text('RISK SCORE',
                                style: pw.TextStyle(
                                    font: montserrat,
                                    fontSize: 8,
                                    color: royalGold,
                                    letterSpacing: 2)),
                          ],
                        ),
                      ),

                      pw.SizedBox(height: 40),

                      // CONDITION STATUS
                      pw.Text('DIAGNOSTIC FINDING',
                          style: pw.TextStyle(
                              font: montserrat,
                              fontSize: 9,
                              color: offWhite.withOpacity(0.5),
                              letterSpacing: 2)),
                      pw.SizedBox(height: 8),
                      pw.Text(condition,
                          style: pw.TextStyle(
                              font: playfair,
                              fontSize: 24,
                              color: _getPdfRiskColor(score),
                              fontWeight: pw.FontWeight.bold)),

                      pw.SizedBox(height: 50),

                      // DATA GRID (Comprehensive Details)
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            child: _buildInvitationDataColumn('PATIENT PROFILE', [
                              'Age: ${report['age']} Years',
                              'Sex: ${report['sex']}',
                              'Diabetes: ${report['diabetes']}',
                              'HbA1c: ${report['hba1c']}%',
                            ], montserrat, montserratBold, royalGold, offWhite),
                          ),
                          pw.Container(height: 80, width: 0.5, color: softGold.withOpacity(0.3)),
                          pw.SizedBox(width: 20),
                          pw.Expanded(
                            child: _buildInvitationDataColumn('CLINICAL HISTORY', [
                              'Perio History: ${report['historyPerio'] ?? 'N/A'}',
                              'Maintenance: ${report['maintenance'] ?? 'N/A'}',
                              'Prosthesis: ${report['prosthesis']}',
                              'Cemented: ${report['cemented'] ?? 'N/A'}',
                            ], montserrat, montserratBold, royalGold, offWhite),
                          ),
                          pw.SizedBox(width: 20),
                          pw.Container(height: 80, width: 0.5, color: softGold.withOpacity(0.3)),
                          pw.SizedBox(width: 20),
                          pw.Expanded(
                            child: _buildInvitationDataColumn('IMPLANT SPECS', [
                              'Surface: ${report['surface']}',
                              'Size: ${report['diameter']}x${report['length']}mm',
                              'Platform Switch: ${report['platformSwitch'] ?? 'N/A'}',
                              'Time in Function: ${report['timeInFunction']} Mos',
                            ], montserrat, montserratBold, royalGold, offWhite),
                          ),
                        ],
                      ),

                      pw.Spacer(),

                      // FOOTER CREDIT (THE REQUESTED PART)
                      pw.Divider(color: softGold, thickness: 0.5),
                      pw.SizedBox(height: 15),
                      pw.Text('This AI prediction system is crafted with excellence by Jainab',
                          style: pw.TextStyle(
                              font: playfairItalic,
                              fontSize: 10,
                              color: royalGold)),
                      pw.SizedBox(height: 5),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Text('OFFICIAL REPORT', style: pw.TextStyle(font: montserrat, fontSize: 6, color: offWhite.withOpacity(0.4), letterSpacing: 2)),
                          pw.SizedBox(width: 20),
                          pw.Text('DATE: ${DateFormat('dd MMM yyyy').format(date)}', style: pw.TextStyle(font: montserrat, fontSize: 6, color: offWhite.withOpacity(0.4), letterSpacing: 2)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'ImplantGuard_Report_${DateFormat('yyyyMMdd').format(date)}.pdf',
    );
  }

  pw.Widget _buildOrnateCorner(PdfColor color, int rotation) {
    return pw.Transform.rotate(
      angle: rotation * 3.14159 / 2,
      child: pw.Container(
        width: 30,
        height: 30,
        child: pw.Stack(
          children: [
            pw.Positioned(top: 0, left: 0, child: pw.Container(width: 30, height: 2, color: color)),
            pw.Positioned(top: 0, left: 0, child: pw.Container(width: 2, height: 30, color: color)),
            pw.Positioned(top: 10, left: 10, child: pw.Container(width: 10, height: 10, decoration: pw.BoxDecoration(border: pw.Border.all(color: color, width: 0.5)))),
          ],
        ),
      ),
    );
  }

  pw.Widget _buildInvitationDataColumn(String title, List<String> items, pw.Font font, pw.Font boldFont, PdfColor titleColor, PdfColor textColor) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(font: font, fontSize: 7, color: titleColor, letterSpacing: 1.5)),
        pw.SizedBox(height: 8),
        ...items.map((item) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 4),
          child: pw.Text(item, style: pw.TextStyle(font: font, fontSize: 9, color: textColor)),
        )),
      ],
    );
  }

  PdfColor _getPdfRiskColor(double score) {
    if (score >= 0.75) return PdfColor.fromInt(0xFFE53935);
    if (score >= 0.50) return PdfColor.fromInt(0xFFFF6B35);
    if (score >= 0.25) return PdfColor.fromInt(0xFFFFA726);
    return PdfColor.fromInt(0xFF43A047);
  }

  @override
  Widget build(BuildContext context) {
    final score = (report['score'] as num?)?.toDouble() ?? 0.0;
    final color = _riskColor(score);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0720),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('REPORT DETAILS',
            style: GoogleFonts.outfit(
                fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 2)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildScoreCard(score, color),
            const SizedBox(height: 32),
            _buildSectionHeader('PATIENT BIOMETRICS'),
            _buildDataGrid([
              _DataPoint(Icons.person_outline, 'AGE', '${report['age']} YRS'),
              _DataPoint(Icons.male_rounded, 'SEX', report['sex']),
              _DataPoint(
                  Icons.bloodtype_outlined, 'DIABETES', report['diabetes']),
              _DataPoint(Icons.percent_rounded, 'HBA1C', '${report['hba1c']}%'),
            ]),
            const SizedBox(height: 32),
            _buildSectionHeader('HARDWARE SPECS'),
            _buildDataGrid([
              _DataPoint(Icons.settings_outlined, 'SURFACE', report['surface']),
              _DataPoint(Icons.straighten_rounded, 'SIZE',
                  '${report['diameter']}x${report['length']}mm'),
              _DataPoint(Icons.build_circle_outlined, 'PROSTHESIS',
                  report['prosthesis']),
              _DataPoint(Icons.timer_outlined, 'FUNCTION',
                  '${report['timeInFunction']} MO'),
            ]),
            const SizedBox(height: 48),
            GradientButton(
              text: 'DOWNLOAD PDF REPORT',
              onPressed: () => _generatePdf(context),
              icon: Icons.picture_as_pdf_rounded,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCard(double score, Color color) {
    return GlassContainer(
      padding: const EdgeInsets.all(32),
      opacity: 0.1,
      color: color,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${(score * 100).toStringAsFixed(1)}',
                style: GoogleFonts.outfit(
                    fontSize: 64,
                    fontWeight: FontWeight.w900,
                    color: Colors.white),
              ),
              const SizedBox(width: 8),
              Text(
                '%',
                style: GoogleFonts.outfit(
                    fontSize: 24, fontWeight: FontWeight.w800, color: color),
              ),
            ],
          ),
          Text(
            'FAILURE RISK SCORE',
            style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white38,
                letterSpacing: 2),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Text(
              report['condition']?.toUpperCase() ?? 'IDENTIFIED',
              style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: color,
                  letterSpacing: 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Text(title,
              style: GoogleFonts.outfit(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF00F0FF),
                  letterSpacing: 2)),
          const SizedBox(width: 16),
          Expanded(child: Divider(color: Colors.white.withOpacity(0.05))),
        ],
      ),
    );
  }

  Widget _buildDataGrid(List<_DataPoint> points) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: points.length,
      itemBuilder: (context, index) {
        final p = points[index];
        return GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          opacity: 0.03,
          child: Row(
            children: [
              Icon(p.icon, size: 18, color: Colors.white24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.label,
                        style: GoogleFonts.outfit(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            color: Colors.white24)),
                    Text(
                      p.value ?? '—',
                      style: GoogleFonts.outfit(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _riskColor(double score) {
    if (score >= 0.75) return const Color(0xFFE53935);
    if (score >= 0.50) return const Color(0xFFFF6B35);
    if (score >= 0.25) return const Color(0xFFFFA726);
    return const Color(0xFF43A047);
  }
}

class _DataPoint {
  final IconData icon;
  final String label;
  final String? value;
  _DataPoint(this.icon, this.label, this.value);
}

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

    // Professional Medical Palette
    final medicalBlue = PdfColor.fromInt(0xFF1A5276);
    final darkGrey = PdfColor.fromInt(0xFF2C3E50);
    final lightGrey = PdfColor.fromInt(0xFFF2F4F4);
    final borderGrey = PdfColor.fromInt(0xFFD5DBDB);
    final pureWhite = PdfColor.fromInt(0xFFFFFFFF);

    // Load Professional Fonts
    final mainFont = await PdfGoogleFonts.openSansRegular();
    final boldFont = await PdfGoogleFonts.openSansBold();
    final titleFont = await PdfGoogleFonts.montserratBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // 1. MEDICAL HEADER
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('ImplantGuard AI',
                          style: pw.TextStyle(
                              font: titleFont,
                              fontSize: 24,
                              color: medicalBlue)),
                      pw.Text('Advanced Dental Implant Stability Analysis',
                          style: pw.TextStyle(
                              font: mainFont, fontSize: 8, color: darkGrey)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('MEDICAL REPORT',
                          style: pw.TextStyle(
                              font: boldFont, fontSize: 14, color: medicalBlue)),
                      pw.Text('Report ID: IG-${DateFormat('yyyyMMdd').format(date)}-${report['id'] ?? '001'}',
                          style: pw.TextStyle(
                              font: mainFont, fontSize: 8, color: darkGrey)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Divider(color: medicalBlue, thickness: 2),
              pw.SizedBox(height: 20),

              // 2. PATIENT INFORMATION SECTION
              _buildReportSectionTitle('PATIENT CLINICAL PROFILE', boldFont, medicalBlue),
              pw.SizedBox(height: 10),
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: lightGrey,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                  border: pw.Border.all(color: borderGrey),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _buildReportDataField('AGE', '${report['age']} Years', mainFont, boldFont, darkGrey),
                    _buildReportDataField('SEX', report['sex'] ?? 'N/A', mainFont, boldFont, darkGrey),
                    _buildReportDataField('DIABETES', report['diabetes'] ?? 'N/A', mainFont, boldFont, darkGrey),
                    _buildReportDataField('HbA1c', '${report['hba1c']}%', mainFont, boldFont, darkGrey),
                    _buildReportDataField('DATE', DateFormat('dd MMM yyyy').format(date), mainFont, boldFont, darkGrey),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),

              // 3. DIAGNOSTIC ASSESSMENT (CORE RESULTS)
              pw.Center(
                child: pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 20),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: medicalBlue, width: 1),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Text('DIAGNOSTIC ASSESSMENT',
                          style: pw.TextStyle(
                              font: boldFont, fontSize: 10, color: medicalBlue, letterSpacing: 1)),
                      pw.SizedBox(height: 15),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.center,
                        children: [
                          pw.Column(
                            children: [
                              pw.Text('${(score * 100).toStringAsFixed(1)}%',
                                  style: pw.TextStyle(
                                      font: boldFont, fontSize: 42, color: _getPdfRiskColor(score))),
                              pw.Text('FAILURE RISK SCORE',
                                  style: pw.TextStyle(
                                      font: mainFont, fontSize: 8, color: darkGrey)),
                            ],
                          ),
                          pw.SizedBox(width: 40),
                          pw.Container(height: 50, width: 1, color: borderGrey),
                          pw.SizedBox(width: 40),
                          pw.Column(
                            children: [
                              pw.Text(condition,
                                  style: pw.TextStyle(
                                      font: boldFont, fontSize: 24, color: _getPdfRiskColor(score))),
                              pw.Text('IDENTIFIED CONDITION',
                                  style: pw.TextStyle(
                                      font: mainFont, fontSize: 8, color: darkGrey)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 30),

              // 4. TECHNICAL DETAILS GRID
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildReportSectionTitle('IMPLANT SPECIFICATIONS', boldFont, medicalBlue),
                        pw.SizedBox(height: 8),
                        _buildReportDetailRow('Surface Type', report['surface'] ?? 'N/A', mainFont, darkGrey),
                        _buildReportDetailRow('Diameter', '${report['diameter']} mm', mainFont, darkGrey),
                        _buildReportDetailRow('Length', '${report['length']} mm', mainFont, darkGrey),
                        _buildReportDetailRow('Time in Function', '${report['timeInFunction']} Months', mainFont, darkGrey),
                        _buildReportDetailRow('Platform Switch', report['platformSwitch'] ?? 'N/A', mainFont, darkGrey),
                      ],
                    ),
                  ),
                  pw.SizedBox(width: 30),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _buildReportSectionTitle('CLINICAL HISTORY', boldFont, medicalBlue),
                        pw.SizedBox(height: 8),
                        _buildReportDetailRow('Perio History', report['historyPerio'] ?? 'N/A', mainFont, darkGrey),
                        _buildReportDetailRow('Maintenance', report['maintenance'] ?? 'N/A', mainFont, darkGrey),
                        _buildReportDetailRow('Prosthesis', report['prosthesis'] ?? 'N/A', mainFont, darkGrey),
                        _buildReportDetailRow('Cemented', report['cemented'] ?? 'N/A', mainFont, darkGrey),
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),

              // 5. PROFESSIONAL FOOTER
              pw.Divider(color: borderGrey, thickness: 1),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Electronic Analysis Certificate - This is an AI generated diagnostic prediction.',
                      style: pw.TextStyle(font: mainFont, fontSize: 7, color: darkGrey.withOpacity(0.6))),
                  pw.Text('Page 1 of 1',
                      style: pw.TextStyle(font: mainFont, fontSize: 7, color: darkGrey.withOpacity(0.6))),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text('This AI prediction system is crafted with excellence by Jainab',
                    style: pw.TextStyle(
                        font: mainFont,
                        fontSize: 9,
                        color: medicalBlue,
                        fontWeight: pw.FontWeight.bold)),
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

  pw.Widget _buildReportSectionTitle(String title, pw.Font font, PdfColor color) {
    return pw.Text(title,
        style: pw.TextStyle(
            font: font, fontSize: 9, color: color, letterSpacing: 1));
  }

  pw.Widget _buildReportDataField(String label, String value, pw.Font font, pw.Font boldFont, PdfColor color) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: pw.TextStyle(font: font, fontSize: 7, color: color.withOpacity(0.6))),
        pw.SizedBox(height: 2),
        pw.Text(value, style: pw.TextStyle(font: boldFont, fontSize: 10, color: color)),
      ],
    );
  }

  pw.Widget _buildReportDetailRow(String label, String value, pw.Font font, PdfColor color) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.Text('$label: ', style: pw.TextStyle(font: font, fontSize: 8, color: color.withOpacity(0.7))),
          pw.Text(value, style: pw.TextStyle(font: font, fontSize: 8, color: color, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  PdfColor _getPdfRiskColor(double score) {
    if (score >= 0.75) return PdfColor.fromInt(0xFFC0392B); // Medical Red
    if (score >= 0.50) return PdfColor.fromInt(0xFFE67E22); // Medical Orange
    if (score >= 0.25) return PdfColor.fromInt(0xFFF1C40F); // Medical Yellow
    return PdfColor.fromInt(0xFF27AE60); // Medical Green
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

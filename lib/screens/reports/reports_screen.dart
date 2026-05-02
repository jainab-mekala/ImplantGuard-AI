import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/custom_bottom_nav.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final key = user != null ? 'analyzer_history_${user.uid}' : 'analyzer_history_public';
      final prefs = await SharedPreferences.getInstance();
      final historyStr = prefs.getStringList(key)?.toList() ?? [];
      final parsed = historyStr.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
      setState(() {
        _history = parsed;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Color _riskColor(double score) {
    if (score >= 0.75) return const Color(0xFFE53935);
    if (score >= 0.50) return const Color(0xFFFF6B35);
    if (score >= 0.25) return const Color(0xFFFFA726);
    return const Color(0xFF43A047);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0720),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D0720), Color(0xFF1A0D3A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF)))
                    : _history.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            itemCount: _history.length,
                            itemBuilder: (context, index) {
                              final item = _history[index];
                              final date = DateTime.tryParse(item['date'] ?? '') ?? DateTime.now();
                              final score = (item['score'] as num?)?.toDouble() ?? 0.0;
                              final condition = item['condition']?.toString() ?? 'Unknown';
                              final color = _riskColor(score);

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: GlassContainer(
                                  padding: const EdgeInsets.all(20),
                                  opacity: 0.05,
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              SizedBox(
                                                width: 50,
                                                height: 50,
                                                child: CircularProgressIndicator(
                                                  value: score,
                                                  strokeWidth: 3,
                                                  backgroundColor: color.withOpacity(0.1),
                                                  valueColor: AlwaysStoppedAnimation<Color>(color),
                                                ),
                                              ),
                                              Text(
                                                '${(score * 100).toStringAsFixed(0)}',
                                                style: GoogleFonts.outfit(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w900,
                                                  color: color,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(width: 20),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  condition.toUpperCase(),
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w800,
                                                    color: Colors.white,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                ),
                                                const SizedBox(height: 6),
                                                Wrap(
                                                  spacing: 12,
                                                  runSpacing: 4,
                                                  crossAxisAlignment: WrapCrossAlignment.center,
                                                  children: [
                                                    Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        const Icon(Icons.calendar_today_rounded, size: 12, color: Colors.white54),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          DateFormat('MMM dd, yyyy').format(date),
                                                          style: GoogleFonts.plusJakartaSans(
                                                            fontSize: 12,
                                                            color: Colors.white54,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        const Icon(Icons.access_time_rounded, size: 12, color: Colors.white54),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          DateFormat('HH:mm').format(date),
                                                          style: GoogleFonts.plusJakartaSans(
                                                            fontSize: 12,
                                                            color: Colors.white54,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      const Divider(height: 1, color: Colors.white10),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          if (item['age'] != null)
                                            Text(
                                              'Patient Age: ${item['age']}Y',
                                              style: GoogleFonts.plusJakartaSans(fontSize: 10, color: Colors.white38),
                                            ),
                                          TextButton(
                                            onPressed: () => context.push('/reports/detail', extra: item),
                                            style: TextButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            child: Row(
                                              children: [
                                                Text(
                                                  'VIEW DETAILS',
                                                  style: GoogleFonts.outfit(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                    color: const Color(0xFF00F0FF),
                                                    letterSpacing: 1,
                                                  ),
                                                ),
                                                const SizedBox(width: 4),
                                                const Icon(Icons.arrow_forward_ios_rounded, size: 8, color: Color(0xFF00F0FF)),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ANALYZER HISTORY',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF00F0FF),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Calculation Reports',
                style: GoogleFonts.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GlassContainer(
            width: 100,
            height: 100,
            borderRadius: 50,
            opacity: 0.05,
            child: Icon(Icons.history_rounded, size: 40, color: Colors.white.withOpacity(0.1)),
          ),
          const SizedBox(height: 24),
          Text(
            'NO REPORTS YET',
            style: GoogleFonts.outfit(
              color: Colors.white.withOpacity(0.2),
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Run an AI Analysis to see history here',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white.withOpacity(0.2),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}


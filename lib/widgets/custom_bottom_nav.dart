import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  const CustomBottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 105,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          // Background Bar with frosted glass effect
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF1A0D3A).withOpacity(0.95),
                  const Color(0xFF0D0720),
                ],
              ),
              border: Border(
                top: BorderSide(
                  color: const Color(0xFF00F0FF).withOpacity(0.08),
                  width: 1,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D0720).withOpacity(0.8),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Home',
                  isSelected: currentIndex == 0,
                  onTap: () => context.go('/dashboard'),
                ),
                _NavItem(
                  icon: Icons.bar_chart_rounded,
                  label: 'Reports',
                  isSelected: currentIndex == 1,
                  onTap: () => context.go('/reports'),
                ),
                const SizedBox(width: 64), // Spacer for floating center button
                _NavItem(
                  icon: Icons.lightbulb_outline_rounded,
                  label: 'Suggestions',
                  isSelected: currentIndex == 3,
                  onTap: () => context.go('/suggestions'),
                ),
                _NavItem(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  isSelected: currentIndex == 4,
                  onTap: () => context.go('/settings'),
                ),
              ],
            ),
          ),

          // ── Floating Center Button ──
          Positioned(
            top: 0,
            child: GestureDetector(
              onTap: () => context.go('/public-analyzer'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF00F0FF),
                          Color(0xFFAA55FF),
                          Color(0xFFFF007A),
                        ],
                        stops: [0.0, 0.5, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00F0FF).withOpacity(0.35),
                          blurRadius: 18,
                          spreadRadius: 2,
                          offset: const Offset(-4, 4),
                        ),
                        BoxShadow(
                          color: const Color(0xFFFF007A).withOpacity(0.30),
                          blurRadius: 18,
                          spreadRadius: 2,
                          offset: const Offset(4, 4),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFF0D0720),
                        width: 4,
                      ),
                    ),
                    child: Icon(
                      Icons.psychology_rounded,
                      color: Colors.white,
                      size: currentIndex == 2 ? 32 : 28,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'AI Analyzer',
                    style: GoogleFonts.outfit(
                      fontSize: 10,
                      fontWeight: currentIndex == 2
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: currentIndex == 2
                          ? const Color(0xFF00F0FF)
                          : Colors.white60,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? const Color(0xFF00F0FF) : Colors.white30;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF00F0FF).withOpacity(0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
                letterSpacing: 0.4,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

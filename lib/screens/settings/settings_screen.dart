import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:implantguard_ai/providers/auth_provider.dart';
import 'package:implantguard_ai/widgets/glass_container.dart';
import 'package:implantguard_ai/widgets/custom_bottom_nav.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProfileProvider);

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
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      userAsync.when(
                        data: (user) => _buildProfileCard(context, user),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 32),
                      _SettingsSection(
                        title: 'ACCESS CONTROL',
                        items: [
                          _SettingItem(
                            icon: Icons.badge_outlined, 
                            label: 'Profile Management', 
                            onTap: () => context.push('/settings/profile')
                          ),
                          _SettingItem(
                            icon: Icons.lock_reset_rounded, 
                            label: 'Change Password', 
                            onTap: () => context.push('/settings/change-password')
                          ),
                          _SettingItem(
                            icon: Icons.notifications_active_outlined, 
                            label: 'Surveillance Alerts', 
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Real-time surveillance alerts are ACTIVE'), backgroundColor: Color(0xFF43A047)),
                              );
                            }
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _SettingsSection(
                        title: 'DOCUMENTATION',
                        items: [
                          _SettingItem(
                            icon: Icons.article_outlined, 
                            label: 'Terms of Access', 
                            onTap: () => context.push('/settings/terms')
                          ),
                          _SettingItem(
                            icon: Icons.verified_user_outlined, 
                            label: 'Privacy Protocol', 
                            onTap: () => context.push('/settings/privacy')
                          ),
                          _SettingItem(
                            icon: Icons.info_outline_rounded, 
                            label: 'System Version', 
                            trailing: 'v2.4.0', 
                            onTap: () => context.push('/settings/about')
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      _buildSignOutButton(context, ref),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 4),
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
                'SYSTEM PREFERENCES',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF00F0FF),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Terminal Settings',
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

  Widget _buildProfileCard(BuildContext context, dynamic user) {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      opacity: 0.05,
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFF00FF9F)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                user?.firstName.isNotEmpty == true ? user!.firstName[0].toUpperCase() : 'U',
                style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w900, color: const Color(0xFF0D0720)),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName?.toUpperCase() ?? 'IDENTIFIED USER',
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'clinical-operator@guard.ai',
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white38),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.phone_android_rounded, size: 12, color: Color(0xFF00F0FF)),
                    const SizedBox(width: 6),
                    Text(
                      user?.phone ?? '+1 000 000 000',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white38),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.push('/settings/profile'),
            child: GlassContainer(
              width: 36,
              height: 36,
              borderRadius: 10,
              opacity: 0.1,
              child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignOutButton(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1A0D3A),
            title: Text('TERMINATE SESSION', style: GoogleFonts.outfit(fontWeight: FontWeight.w900, color: Colors.white)),
            content: Text('Are you sure you want to log out of this clinical terminal?', style: GoogleFonts.plusJakartaSans(color: Colors.white60)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF4444)),
                child: const Text('LOGOUT'),
              ),
            ],
          ),
        );
        if (confirm == true) {
          await ref.read(authServiceProvider).signOut();
          if (context.mounted) context.go('/auth/login');
        }
      },
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 16),
        color: const Color(0xFFFF4444),
        opacity: 0.05,
        border: Border.all(color: const Color(0xFFFF4444).withOpacity(0.2)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.power_settings_new_rounded, color: Color(0xFFFF4444), size: 18),
            const SizedBox(width: 12),
            Text(
              'TERMINATE SYSTEM SESSION',
              style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w800, color: const Color(0xFFFF4444), letterSpacing: 2),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<_SettingItem> items;
  const _SettingsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title,
            style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white24, letterSpacing: 2),
          ),
        ),
        GlassContainer(
          opacity: 0.03,
          child: Column(
            children: items.asMap().entries.map((entry) {
              final isLast = entry.key == items.length - 1;
              return Column(
                children: [
                  entry.value,
                  if (!isLast) Divider(color: Colors.white.withOpacity(0.05), height: 1, indent: 56),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback onTap;

  const _SettingItem({required this.icon, required this.label, this.trailing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: const Color(0xFF00F0FF), size: 18),
      ),
      title: Text(
        label,
        style: GoogleFonts.outfit(color: Colors.white.withOpacity(0.8), fontSize: 14, fontWeight: FontWeight.w600),
      ),
      trailing: trailing != null
          ? Text(trailing!, style: GoogleFonts.outfit(color: Colors.white24, fontSize: 12, fontWeight: FontWeight.w700))
          : Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withOpacity(0.1), size: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

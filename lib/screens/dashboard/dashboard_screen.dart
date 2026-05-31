import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/custom_bottom_nav.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentUserProfileProvider);
    final statsAsync = ref.watch(dashboardStatsProvider);
    final criticalAsync = ref.watch(criticalImplantsProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D0720), Color(0xFF1A0D3A), Color(0xFF0D0720)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 160,
              pinned: true,
              stretch: true,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                stretchModes: const [StretchMode.blurBackground, StretchMode.zoomBackground],
                background: Stack(
                  children: [
                    // Decorative glow
                    Positioned(
                      top: -100,
                      right: -100,
                      child: Container(
                        width: 300,
                        height: 300,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF00F0FF).withOpacity(0.1),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
                      child: profileAsync.when(
                        data: (profile) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                GlassContainer(
                                  width: 52,
                                  height: 52,
                                  borderRadius: 26,
                                  blur: 10,
                                  opacity: 0.1,
                                  child: Center(
                                    child: Text(
                                      profile?.firstName.isNotEmpty == true
                                          ? profile!.firstName[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        color: Color(0xFF00F0FF),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 22,
                                        fontFamily: 'Outfit',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        profile?.firstName.isNotEmpty == true
                                            ? 'Hello, ${profile!.firstName}'
                                            : 'Clinical Dashboard',
                                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                          fontSize: 24, // Reduced from default displayMedium for better fit
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(0xFF00FF9F),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'SYSTEMS ACTIVE · LIVE', // Shortened to prevent overflow
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              color: const Color(0xFF00FF9F).withOpacity(0.8),
                                              letterSpacing: 1.0,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // Notification button
                                _NotificationButton(criticalAsync: criticalAsync),
                              ],
                            ),
                          ],
                        ),
                        loading: () => const Center(
                          child: CircularProgressIndicator(color: Color(0xFF00F0FF), strokeWidth: 2),
                        ),
                        error: (_, __) => const Text(
                          'Clinical Dashboard',
                          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Grid
                    statsAsync.when(
                      data: (stats) => Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              label: 'Total Analyses',
                              value: '${stats['implants'] ?? 0}',
                              icon: Icons.analytics_outlined,
                              color: const Color(0xFF00F0FF),
                              onTap: () => context.go('/reports'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: StatCard(
                              label: 'High Risk cases',
                              value: '${stats['critical'] ?? 0}',
                              icon: Icons.warning_amber_outlined,
                              color: const Color(0xFFFF6B35),
                              isAlert: (stats['critical'] ?? 0) > 0,
                              onTap: () => context.go('/monitoring'),
                            ),
                          ),
                        ],
                      ),
                      loading: () => const Center(
                        child: CircularProgressIndicator(color: Color(0xFF00F0FF)),
                      ),
                      error: (_, __) => const SizedBox.shrink(),
                    ),

                    const SizedBox(height: 32),

                    // Quick actions section
                    const _SectionHeader(title: 'Clinical Intelligence'),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _QuickAction(
                          icon: Icons.biotech_outlined,
                          label: 'AI RISK\nANALYZER',
                          color: const Color(0xFF00FF9F),
                          onTap: () => context.go('/public-analyzer'),
                        ),
                        const SizedBox(width: 16),
                        _QuickAction(
                          icon: Icons.lightbulb_outline_rounded,
                          label: 'CLINICAL\nSUGGESTIONS',
                          color: const Color(0xFF00F0FF),
                          onTap: () => context.go('/suggestions'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _QuickAction(
                          icon: Icons.person_outline_rounded,
                          label: 'USER\nPROFILE',
                          color: const Color(0xFFA555EC),
                          onTap: () => context.go('/settings'),
                        ),
                        const SizedBox(width: 16),
                        _QuickAction(
                          icon: Icons.assessment_outlined,
                          label: 'SYSTEM\nREPORTS',
                          color: const Color(0xFFFFD700),
                          onTap: () => context.go('/reports'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 40),

                    // System Info Card
                    GestureDetector(
                      onTap: () => context.push('/settings/about'),
                      child: GlassContainer(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Color(0xFF00F0FF)),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'AI Model v2.4.0 Active',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    'Last encrypted sync: 2 minutes ago',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.5),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: Colors.white24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 0),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  final AsyncValue<dynamic> criticalAsync;
  const _NotificationButton({required this.criticalAsync});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () {},
        ),
        criticalAsync.when(
          data: (critical) => (critical as List).isNotEmpty
              ? Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4444),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: const Color(0xFFFF4444).withOpacity(0.5), blurRadius: 4),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFF00F0FF),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Color(0xFF00F0FF),
            letterSpacing: 2.0,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: GlassContainer(
          padding: const EdgeInsets.symmetric(vertical: 20),
          opacity: 0.05,
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


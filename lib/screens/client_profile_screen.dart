import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../core/models/user_model.dart';
import '../core/services/user_service.dart';
import '../core/services/auth_service.dart';
import '../core/services/appointment_service.dart';
import '../core/theme.dart';

class ClientProfileScreen extends StatefulWidget {
  const ClientProfileScreen({super.key});

  @override
  State<ClientProfileScreen> createState() => _ClientProfileScreenState();
}

class _ClientProfileScreenState extends State<ClientProfileScreen> {
  bool _isLoading = true;
  UserModel? _user;
  int _appointmentCount = 0;
  int _uniqueShopsCount = 0;
  double _averageRating = 5.0; // Default or calculated if available

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final res = await UserService().getMe();
    final apptsRes = await AppointmentService().getMyBookings();

    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _user = res.data as UserModel;
          if (apptsRes.success && apptsRes.data != null) {
            final List appts = apptsRes.data as List;
            _appointmentCount = appts.length;
            
            // Calculate unique shops
            final shopIds = appts.map((a) => a.shopId).toSet();
            _uniqueShopsCount = shopIds.length;
          }
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: ShadcnTheme.background,
        body: const Center(child: CircularProgressIndicator(color: Color(0xFFFFA12E), strokeWidth: 3)),
      );
    }
    
    final name = _user?.fullName ?? 'User';
    final email = _user?.email ?? '';
    final initials = name.isNotEmpty
        ? name.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase()
        : 'U';

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ──
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: ShadcnTheme.card,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                boxShadow: ShadcnTheme.shadowSm,
                border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 28), // ← was (24,20,24,36)
                  child: Column(
                    children: [
                      // Avatar
                      Container(
                        width: 80, // ← was 88
                        height: 80,
                        decoration: BoxDecoration(
                          color: ShadcnTheme.primary,
                          shape: BoxShape.circle,
                          boxShadow: ShadcnTheme.shadowMd,
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: GoogleFonts.inter(
                              color: ShadcnTheme.primaryForeground,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name,
                        style: GoogleFonts.inter(
                          color: ShadcnTheme.foreground,
                          fontSize: 20, // ← was 22
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: GoogleFonts.inter(
                          color: ShadcnTheme.mutedForeground,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Stats row
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                        decoration: BoxDecoration(
                          color: ShadcnTheme.background,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: ShadcnTheme.border),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _StatColumn(value: '$_appointmentCount', label: 'Visits'),
                              VerticalDivider(color: ShadcnTheme.border, width: 32),
                              _StatColumn(value: '$_uniqueShopsCount', label: 'Shops'),
                              VerticalDivider(color: ShadcnTheme.border, width: 32),
                              _StatColumn(value: '$_averageRating', label: 'Rating'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Content ──
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40), // ← was (24,24,24,40)
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Account section
                _SectionHeader('My Account'),
                const SizedBox(height: 10), // ← was 12
                _MenuCard(
                  items: [
                    _MenuItem(
                      icon: LucideIcons.user,
                      color: const Color(0xFF3B82F6),
                      title: 'Personal Information',
                      subtitle: 'Name, email, phone',
                      onTap: () => context.push('/profile/edit'),
                    ),
                    _MenuItem(
                      icon: LucideIcons.calendar,
                      color: const Color(0xFF10B981),
                      title: 'My bookings',
                      subtitle: '$_appointmentCount in total',
                      badge: '$_appointmentCount',
                      onTap: () => context.go('/my-bookings'),
                    ),
                    _MenuItem(
                      icon: LucideIcons.heart,
                      color: const Color(0xFFEF4444),
                      title: 'Favorite shops',
                      subtitle: 'Access your favorites',
                      onTap: () => context.push('/favorites'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // App section
                _SectionHeader('Preferences'),
                const SizedBox(height: 12),
                _MenuCard(
                  items: [
                    _MenuItem(
                      icon: LucideIcons.bell,
                      color: const Color(0xFFFFA12E),
                      title: 'Notifications',
                      subtitle: 'Reminders and alerts',
                      onTap: () => context.push('/settings/notifications'),
                    ),
                    _MenuItem(
                      icon: LucideIcons.settings,
                      color: const Color(0xFF8B5CF6),
                      title: 'Settings',
                      subtitle: 'Language, theme',
                      onTap: () => context.push('/settings'),
                    ),
                    _MenuItem(
                      icon: LucideIcons.helpCircle,
                      color: const Color(0xFF797979),
                      title: 'Help & Support',
                      subtitle: 'FAQ, contact',
                      onTap: () => context.push('/support'),
                    ),
                    _MenuItem(
                      icon: LucideIcons.info,
                      color: const Color(0xFF797979),
                      title: 'About SalonTime',
                      subtitle: 'Version 1.0.0',
                      onTap: () => context.push('/about'),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                // Logout button
                GestureDetector(
                  onTap: () async {
                    HapticFeedback.mediumImpact();
                    await AuthService().logout();
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14), // ← was 16
                      decoration: BoxDecoration(
                        color: ShadcnTheme.destructive.withOpacity(0.08), // ← was 0.1
                        borderRadius: BorderRadius.circular(14), // ← was 16
                        border: Border.all(color: ShadcnTheme.destructive.withOpacity(0.18)), // ← was 0.2
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.logOut, color: ShadcnTheme.destructive, size: 18),
                          const SizedBox(width: 10),
                          Text(
                            'Log out',
                            style: GoogleFonts.inter(
                              color: ShadcnTheme.destructive,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;
  const _StatColumn({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.inter(
                color: ShadcnTheme.foreground, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label,
            style: GoogleFonts.inter(
                color: ShadcnTheme.mutedForeground, fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.inter(
        fontSize: 10, // ← was 11
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: ShadcnTheme.mutedForeground,
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback? onTap;

  const _MenuItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.badge,
    this.onTap,
  });
}

class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ShadcnTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
        boxShadow: ShadcnTheme.shadowSm,
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final isLast = i == items.length - 1;
          return Column(
            children: [
              InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  item.onTap?.call();
                },
                borderRadius: isLast
                    ? const BorderRadius.vertical(bottom: Radius.circular(16))
                    : i == 0
                        ? const BorderRadius.vertical(top: Radius.circular(16))
                        : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // ← was (16,14)
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: item.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.icon, color: item.color, size: 18),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0xFF185C5C),
                                )),
                            Text(item.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF94A3B8),
                                )),
                          ],
                        ),
                      ),
                      if (item.badge != null)
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(item.badge!,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700)),
                        ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          size: 12, color: Color(0xFFCBD5E1)),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                const Divider(height: 1, indent: 68, color: Color(0xFFF6F6F6)),
            ],
          );
        }).toList(),
      ),
    );
  }
}


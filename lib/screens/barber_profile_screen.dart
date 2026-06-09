import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../core/models/shop_model.dart';
import '../core/services/shop_service.dart';
import '../core/services/auth_service.dart';
import '../core/theme.dart';

class BarberProfileScreen extends StatefulWidget {
  const BarberProfileScreen({super.key});

  @override
  State<BarberProfileScreen> createState() => _BarberProfileScreenState();
}

class _BarberProfileScreenState extends State<BarberProfileScreen> {
  bool _isLoading = true;
  ShopModel? _shop;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final res = await ShopService().getMyShop();
    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _shop = res.data as ShopModel;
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

    final shopName = _shop?.name ?? 'My Shop';
    final initials = shopName.trim().isNotEmpty ? shopName.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase() : 'M';
    final isActive = _shop?.status == 'ACTIVE';

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: ShadcnTheme.card,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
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
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 88, // ← was 96
                            height: 88,
                            decoration: BoxDecoration(
                              color: ShadcnTheme.primary,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: ShadcnTheme.shadowMd,
                            ),
                            child: Center(
                              child: Text(
                                initials,
                                style: GoogleFonts.inter(
                                  color: ShadcnTheme.primaryForeground,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -2,
                            right: -2,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: ShadcnTheme.card,
                                shape: BoxShape.circle,
                                border: Border.all(color: ShadcnTheme.border, width: 2),
                                boxShadow: ShadcnTheme.shadowSm,
                              ),
                              child: Icon(Icons.camera_alt_rounded, size: 13, color: ShadcnTheme.primary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10), // ← was 14
                      Text(
                        shopName,
                        style: GoogleFonts.inter(
                          color: ShadcnTheme.foreground,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6), // ← was 8
                      // Status badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isActive
                              ? const Color(0xFF10B981).withOpacity(0.1)
                              : ShadcnTheme.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(
                            color: isActive
                                ? const Color(0xFF10B981).withOpacity(0.2)
                                : ShadcnTheme.accent.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: isActive ? const Color(0xFF10B981) : ShadcnTheme.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isActive ? 'SHOP ACTIVE' : 'PENDING APPROVAL',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: isActive ? const Color(0xFF10B981) : ShadcnTheme.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16), // ← was 20
                      // Stats
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), // ← was all(20)
                        decoration: BoxDecoration(
                          color: ShadcnTheme.fieldFill,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _StatItem(value: '0', label: 'Today', icon: LucideIcons.calendar),
                            _StatItem(value: '0', label: 'Week', icon: LucideIcons.barChart),
                            _StatItem(value: '4.8', label: 'Rating', icon: LucideIcons.star, isLast: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Pending notice
          if (!isActive)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ShadcnTheme.accent.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ShadcnTheme.accent.withOpacity(0.2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded, color: ShadcnTheme.accent, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Application under review',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: ShadcnTheme.accent,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Our team will review your application within 24–48 business hours.',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: ShadcnTheme.accent.withOpacity(0.75),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Menu
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40), // ← was (24,24,24,40)
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (isActive) ...[
                  _SectionHeader('SHOP MANAGEMENT'),
                  const SizedBox(height: 10), // ← was 12
                  _MenuCard(
                    items: [
                      _MenuItem(
                        icon: LucideIcons.calendar,
                        color: const Color(0xFF3B82F6),
                        title: 'Schedule & Bookings',
                        subtitle: 'View your appointments',
                        onTap: () => context.go('/barber-bookings'),
                      ),
                      _MenuItem(
                        icon: LucideIcons.scissors,
                        color: const Color(0xFFFFA12E),
                        title: 'My Services',
                        subtitle: 'Manage prices and services',
                        onTap: () => context.go('/services'),
                      ),
                      _MenuItem(
                        icon: LucideIcons.users,
                        color: const Color(0xFF10B981),
                        title: 'My Team',
                        subtitle: 'Barbers and collaborators',
                        onTap: () => context.push('/barber/team'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16), // ← was 20
                ],
                _SectionHeader('SETTINGS'),
                const SizedBox(height: 10),
                _MenuCard(
                  items: [
                    _MenuItem(
                      icon: LucideIcons.store,
                      color: const Color(0xFF8B5CF6),
                      title: 'Shop settings',
                      subtitle: 'Hours, photos, description',
                      onTap: () => context.push('/barber/shop-settings'),
                    ),
                    _MenuItem(
                      icon: LucideIcons.bell,
                      color: const Color(0xFFFFA12E),
                      title: 'Notifications',
                      subtitle: 'Alerts and reminders',
                      onTap: () => context.push('/settings/notifications'),
                    ),
                    _MenuItem(
                      icon: LucideIcons.helpCircle,
                      color: const Color(0xFF797979),
                      title: 'Help & Support',
                      subtitle: 'Contact and documentation',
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
                const SizedBox(height: 20), // ← was 28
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
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: ShadcnTheme.destructive.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: ShadcnTheme.destructive.withOpacity(0.18)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.logOut, color: ShadcnTheme.destructive, size: 17),
                        const SizedBox(width: 9),
                        Text(
                          'Log out',
                          style: GoogleFonts.inter(
                            color: ShadcnTheme.destructive,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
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

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final bool isLast;
  const _StatItem({required this.value, required this.label, required this.icon, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: GoogleFonts.inter(color: ShadcnTheme.foreground, fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: GoogleFonts.inter(
                color: ShadcnTheme.mutedForeground,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
        if (!isLast) ...[
          const SizedBox(width: 16),
          Container(height: 22, width: 1, color: ShadcnTheme.border),
          const SizedBox(width: 16),
        ],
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
      title,
      style: GoogleFonts.inter(
        fontSize: 10,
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
        borderRadius: BorderRadius.circular(18),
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
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: item.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.icon, color: item.color, size: 17),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: ShadcnTheme.foreground,
                              ),
                            ),
                            Text(
                              item.subtitle,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: ShadcnTheme.mutedForeground,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (item.badge != null) ...[
                        Container(
                          margin: const EdgeInsets.only(right: 7),
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3B82F6),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            item.badge!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                      const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: Color(0xFFCBD5E1)),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                const Divider(height: 1, indent: 62, color: Color(0xFFF6F6F6)),
            ],
          );
        }).toList(),
      ),
    );
  }
}

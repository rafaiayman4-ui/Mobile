import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      appBar: AppBar(
        backgroundColor: ShadcnTheme.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(LucideIcons.chevronLeft, color: ShadcnTheme.foreground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings',
          style: GoogleFonts.inter(
            color: ShadcnTheme.foreground,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        shape: Border(bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.5))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('APPLICATION'),
          const SizedBox(height: 12),
          _buildMenuCard(context, [
            _buildMenuItem(
              context,
              icon: LucideIcons.bell,
              color: const Color(0xFF3B82F6),
              title: 'Notifications',
              subtitle: 'Manage alerts and reminders',
              onTap: () => context.push('/settings/notifications'),
            ),
            _buildMenuItem(
              context,
              icon: LucideIcons.languages,
              color: const Color(0xFF10B981),
              title: 'Language',
              subtitle: 'English (Selected)',
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Choose Language'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text('French'),
                          leading: const Text('🇫🇷'),
                          onTap: () => Navigator.pop(context),
                        ),
                        ListTile(
                          title: const Text('Arabic'),
                          leading: const Text('🇩🇿'),
                          onTap: () => Navigator.pop(context),
                        ),
                        ListTile(
                          title: const Text('English'),
                          leading: const Text('🇬🇧'),
                          trailing: const Icon(Icons.check, color: Color(0xFF10B981)),
                          onTap: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            _buildMenuItem(
              context,
              icon: LucideIcons.moon,
              color: const Color(0xFF8B5CF6),
              title: 'Theme',
              subtitle: 'Light (Premium)',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Dark mode will be available in the next update!'))
                );
              },
            ),
            _buildMenuItem(
              context,
              icon: LucideIcons.server,
              color: const Color(0xFF6366F1),
              title: 'Server Configuration',
              subtitle: 'Change backend IP',
              onTap: () => context.push('/server-config'),
            ),
          ]),
          const SizedBox(height: 28),
          _buildSectionHeader('SECURITY & PRIVACY'),
          const SizedBox(height: 12),
          _buildMenuCard(context, [
            _buildMenuItem(
              context,
              icon: LucideIcons.lock,
              color: const Color(0xFFEF4444),
              title: 'Change password',
              subtitle: 'Update your credentials',
              onTap: () {},
            ),
            _buildMenuItem(
              context,
              icon: LucideIcons.shieldCheck,
              color: const Color(0xFFFFA12E),
              title: 'Privacy',
              subtitle: 'Manage your data',
              onTap: () {},
            ),
          ]),
          const SizedBox(height: 40),
          Center(
            child: TextButton(
              onPressed: () {},
              child: Text(
                'Delete my account',
                style: TextStyle(
                  color: Color(0xFFDC2626),
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: ShadcnTheme.mutedForeground,
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: ShadcnTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
        boxShadow: ShadcnTheme.shadowSm,
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final idx = entry.key;
          final widget = entry.value;
          final isLast = idx == items.length - 1;
          return Column(
            children: [
              widget,
              if (!isLast) const Divider(height: 1, indent: 56, color: Color(0xFFF6F6F6)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: ShadcnTheme.foreground,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: ShadcnTheme.mutedForeground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 12, color: Color(0xFFCBD5E1)),
          ],
        ),
      ),
    );
  }
}


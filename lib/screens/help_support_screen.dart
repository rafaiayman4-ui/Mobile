import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';
import 'package:google_fonts/google_fonts.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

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
          'Help & Support',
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
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32), // ← was 24
        children: [
          Text(
            'How can we help you?',
            style: GoogleFonts.inter(
              fontSize: 20, // ← was 22
              fontWeight: FontWeight.w900,
              color: ShadcnTheme.foreground,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 16), // ← was 24

          // FAQ Section
          _buildSectionTitle('FREQUENTLY ASKED QUESTIONS'),
          const SizedBox(height: 12),
          _buildSupportCard([
            _buildSupportItem('How to cancel a booking?'),
            _buildSupportItem('How to become a Barber partner?'),
            _buildSupportItem('Edit my information'),
            _buildSupportItem('Payment and billing'),
          ]),

          const SizedBox(height: 24), // ← was 32

          // Contact Section
          _buildSectionTitle('CONTACT US'),
          const SizedBox(height: 12),
          _buildContactButton(
            icon: LucideIcons.messageCircle,
            title: 'Live Chat',
            subtitle: 'Response in less than 5 min',
            color: const Color(0xFF3B82F6),
          ),
          const SizedBox(height: 12),
          _buildContactButton(
            icon: LucideIcons.mail,
            title: 'Send an email',
            subtitle: 'support@salontime.dz',
            color: const Color(0xFFFFA12E),
          ),
          const SizedBox(height: 12),
          _buildContactButton(
            icon: LucideIcons.phone,
            title: 'Call support',
            subtitle: '+213 (0) 555 12 34 56',
            color: const Color(0xFF10B981),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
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

  Widget _buildSupportCard(List<Widget> items) {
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
              if (!isLast) const Divider(height: 1, indent: 20, color: Color(0xFFF6F6F6)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSupportItem(String title) {
    return ListTile(
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: ShadcnTheme.foreground,
        ),
      ),
      trailing: Icon(LucideIcons.chevronRight, size: 14, color: Color(0xFFCBD5E1)),
      onTap: () => HapticFeedback.selectionClick(),
    );
  }

  Widget _buildContactButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () => HapticFeedback.lightImpact(),
      child: Container(
        padding: const EdgeInsets.all(16), // ← was 20
        decoration: BoxDecoration(
          color: ShadcnTheme.card,
          borderRadius: BorderRadius.circular(18), // ← was 20
          border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
          boxShadow: ShadcnTheme.shadowSm,
        ),
        child: Row(
          children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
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
          Icon(LucideIcons.externalLink, size: 14, color: Color(0xFFCBD5E1)),
        ],
      ),
    ),
  );
}
}


import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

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
          'About',
          style: GoogleFonts.inter(
            color: ShadcnTheme.foreground,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        shape: Border(bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.5))),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Logo
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: ShadcnTheme.primary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: ShadcnTheme.shadowMd,
              ),
              child: Icon(Icons.content_cut_rounded, size: 50, color: ShadcnTheme.primaryForeground),
            ),
            const SizedBox(height: 24),
            Text(
              'SalonTime',
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: ShadcnTheme.foreground,
                letterSpacing: -1,
              ),
            ),
            Text(
              'Version 1.0.0 (Premium)',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: ShadcnTheme.mutedForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 40),

            Text(
              'SalonTime is the leading platform for hairdressing in Algeria. We connect the best barbers with demanding clients for an exceptional grooming experience.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: ShadcnTheme.mutedForeground,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 48),

            _buildLinkItem('Terms of Service'),
            _buildLinkItem('Privacy Policy'),
            _buildLinkItem('Follow us on Instagram'),
            _buildLinkItem('Official Website'),

            const SizedBox(height: 64),
            Text(
              '© 2026 SalonTime. All rights reserved.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFFCBD5E1),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkItem(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ShadcnTheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Icon(LucideIcons.externalLink, size: 14, color: ShadcnTheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import '../features/auth/auth_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';

class RegisterScreen extends ConsumerWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              // Back button
              GestureDetector(
                onTap: () => context.pop(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: ShadcnTheme.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ShadcnTheme.border),
                    boxShadow: ShadcnTheme.shadowSm,
                                  ),
                  child: Icon(LucideIcons.chevronLeft,
                      size: 16, color: ShadcnTheme.foreground),
                ),
              ),
              const SizedBox(height: 40),
              // Logo
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFA12E), Color(0xFFFFA12E)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(LucideIcons.scissors,
                        size: 22, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'SalonTime',
                    style: GoogleFonts.inter(
                      color: ShadcnTheme.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Text(
                'Rejoindre\nSalonTime',
                style: GoogleFonts.inter(
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  height: 1.1,
                  color: ShadcnTheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Choisissez votre profil pour commencer.',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: ShadcnTheme.mutedForeground,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 52),
              // Client card
              _RoleCard(
                icon: LucideIcons.user,
                title: 'Je suis un Client',
                subtitle: 'Découvrez et réservez les meilleurs salons près de chez vous.',
                accentColor: ShadcnTheme.info,
                onTap: () => context.go('/register/client'),
                features: const ['Réservation en ligne', 'Suivi en temps réel', 'Historique des visites'],
              ),
              const SizedBox(height: 16),
              // Barber card
              _RoleCard(
                icon: LucideIcons.scissors,
                title: 'Je suis un Barber',
                subtitle: 'Gérez votre salon, équipe et agenda depuis une seule app.',
                accentColor: ShadcnTheme.accent,
                onTap: () => context.go('/register/barber'),
                features: const ['Gestion du planning', 'Profil professionnel', 'Demande d\'adhésion'],
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Déjà un compte ? ',
                      style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground, fontSize: 14),
                    ),
                    GestureDetector(
                      onTap: () => context.go('/login'),
                      child: Text(
                        'Se connecter',
                        style: GoogleFonts.inter(
                          color: ShadcnTheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;
  final List<String> features;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: ShadcnTheme.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
          boxShadow: ShadcnTheme.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Icon(icon, size: 24, color: accentColor),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          color: ShadcnTheme.foreground,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          color: ShadcnTheme.mutedForeground,
                          fontSize: 13,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(LucideIcons.chevronRight,
                    size: 14, color: accentColor),
              ],
            ),
            const SizedBox(height: 20),
            Container(height: 1, color: ShadcnTheme.border.withOpacity(0.5)),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: features.map((f) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accentColor.withOpacity(0.2)),
                ),
                  child: Text(
                    f,
                    style: GoogleFonts.inter(
                      color: accentColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }
}


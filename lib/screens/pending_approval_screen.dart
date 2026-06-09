import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/services/auth_service.dart';
import 'package:go_router/go_router.dart';

class PendingApprovalScreen extends StatefulWidget {
  const PendingApprovalScreen({super.key});

  @override
  State<PendingApprovalScreen> createState() => _PendingApprovalScreenState();
}

class _PendingApprovalScreenState extends State<PendingApprovalScreen> {
  bool _isRefreshing = false;

  Future<void> _checkStatus() async {
    setState(() => _isRefreshing = true);
    final res = await AuthService().checkCurrentStatus();
    if (mounted) {
      setState(() => _isRefreshing = false);
      if (res.success && res.data != null) {
        final status = res.data['status'];
        if (status == 'ACTIVE') {
          context.go('/dashboard');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Still waiting for validation...'))
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // High-end Status Illustration
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: ShadcnTheme.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(color: ShadcnTheme.primary.withOpacity(0.2)),
                    ),
                    child: Icon(LucideIcons.clock, size: 44, color: ShadcnTheme.primary),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: ShadcnTheme.primary,
                        shape: BoxShape.circle,
                        boxShadow: ShadcnTheme.shadowSm,
                      ),
                      child: Icon(LucideIcons.check, color: ShadcnTheme.primaryForeground, size: 14),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Text(
                'Review in progress',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                  color: ShadcnTheme.foreground,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Your request to join SalonTime has been submitted.\nOur team validates each shop to ensure the platform\'s excellence.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: ShadcnTheme.mutedForeground,
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 48),

              // Status timeline card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: ShadcnTheme.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
                  boxShadow: ShadcnTheme.shadowSm,
                ),
                child: Column(
                  children: [
                    _TimelineStep(
                      icon: LucideIcons.fileText,
                      iconColor: ShadcnTheme.primary,
                      title: 'Application submitted',
                      subtitle: 'Receipt confirmed',
                      isActive: true,
                      isDone: true,
                    ),
                    _TimelineDivider(isDone: true),
                    _TimelineStep(
                      icon: LucideIcons.search,
                      iconColor: ShadcnTheme.primary,
                      title: 'Compliance review',
                      subtitle: 'Average time: 24–48 hours',
                      isActive: true,
                      isDone: false,
                    ),
                    _TimelineDivider(isDone: false),
                    _TimelineStep(
                      icon: LucideIcons.checkCircle,
                      iconColor: ShadcnTheme.mutedForeground,
                      title: 'Account activation',
                      subtitle: 'Full access to your dashboard',
                      isActive: false,
                      isDone: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Refresh Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isRefreshing ? null : _checkStatus,
                  icon: _isRefreshing 
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(LucideIcons.refreshCw, size: 16),
                  label: Text(
                    _isRefreshing ? 'Checking...' : 'Refresh status',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ShadcnTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Logout
              TextButton.icon(
                onPressed: () async {
                  await AuthService().logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
                icon: const Icon(LucideIcons.logOut, size: 16),
                label: Text(
                  'Log out from session',
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: ShadcnTheme.destructive,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _TimelineStep extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool isActive;
  final bool isDone;
  const _TimelineStep({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.isActive,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isActive ? iconColor.withOpacity(0.12) : ShadcnTheme.mutedForeground.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: isActive ? iconColor : ShadcnTheme.mutedForeground.withOpacity(0.3)),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isActive ? ShadcnTheme.foreground : ShadcnTheme.mutedForeground.withOpacity(0.5),
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isActive ? ShadcnTheme.mutedForeground : ShadcnTheme.mutedForeground.withOpacity(0.3),
                ),
              ),
            ],
          ),
        ),
        if (isDone)
          Icon(LucideIcons.check, size: 16, color: ShadcnTheme.primary),
      ],
    );
  }
}

class _TimelineDivider extends StatelessWidget {
  final bool isDone;
  const _TimelineDivider({required this.isDone});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 21, top: 4, bottom: 4),
      child: Container(
        width: 2,
        height: 24,
        color: isDone ? ShadcnTheme.primary : ShadcnTheme.border.withOpacity(0.5),
      ),
    );
  }
}


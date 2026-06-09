import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/custom_text_field.dart';
import '../core/theme.dart';
import '../core/services/auth_service.dart';

class RegisterClientScreen extends StatefulWidget {
  const RegisterClientScreen({super.key});

  @override
  State<RegisterClientScreen> createState() => _RegisterClientScreenState();
}

class _RegisterClientScreenState extends State<RegisterClientScreen> {
  bool _isLoading = false;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // Step progress dots
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 4,
                      decoration: BoxDecoration(
                        color: ShadcnTheme.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 8,
                      height: 4,
                      decoration: BoxDecoration(
                        color: ShadcnTheme.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.2, end: 0),
                const SizedBox(height: 24), // ← was 32

                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: ShadcnTheme.primary.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Icon(LucideIcons.user, color: ShadcnTheme.primary, size: 24),
                  ),
                ).animate().fadeIn(delay: 100.ms).scale(),
                const SizedBox(height: 16), // ← was 24

                Text(
                  'Create an account',
                  style: GoogleFonts.inter(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: ShadcnTheme.foreground,
                  ),
                ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                const SizedBox(height: 4), // ← was 8
                Text(
                  'Join the largest hair platform in Algeria.',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: ShadcnTheme.mutedForeground,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ).animate().fadeIn(delay: 300.ms),
                const SizedBox(height: 20), // ← was 32

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: ShadcnTheme.info.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ShadcnTheme.info.withOpacity(0.15)),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.info, color: ShadcnTheme.info, size: 17),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Free and no commitment. Cancel anytime.',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: ShadcnTheme.info,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
                const SizedBox(height: 20), // ← was 32

                // Form fields — tightened
                _IconLabelField(
                  icon: LucideIcons.user,
                  label: 'Full Name',
                  child: CustomTextField(
                    label: '',
                    hintText: 'Ahmed Benamara',
                    controller: _nameController,
                  ),
                ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.05, end: 0),
                const SizedBox(height: 10), // ← was 16
                _IconLabelField(
                  icon: LucideIcons.mail,
                  label: 'Email / Phone',
                  child: CustomTextField(
                    label: '',
                    hintText: '0550 000 000',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.05, end: 0),
                const SizedBox(height: 10), // ← was 16
                _IconLabelField(
                  icon: LucideIcons.lock,
                  label: 'Password',
                  child: CustomTextField(
                    label: '',
                    hintText: '••••••••',
                    controller: _passwordController,
                    isPassword: true,
                  ),
                ).animate().fadeIn(delay: 700.ms).slideX(begin: -0.05, end: 0),

                const SizedBox(height: 24), // ← was 32

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () async {
                            HapticFeedback.mediumImpact();
                            setState(() => _isLoading = true);
                            final res = await AuthService().registerClient({
                              'fullName': _nameController.text,
                              'email': _emailController.text,
                              'password': _passwordController.text,
                              'phoneNumber': '0000000000',
                            });
                            if (mounted) {
                              setState(() => _isLoading = false);
                              if (res.success) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registration successful! Please log in.')));
                                context.go('/login');
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Error')));
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ShadcnTheme.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            "Sign up",
                            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                  ),
                ).animate().fadeIn(delay: 850.ms).scale(begin: const Offset(0.98, 0.98)),
                const SizedBox(height: 24), // ← was 32

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _trustBadge(LucideIcons.lock, 'Secure'),
                    const SizedBox(width: 20),
                    _trustBadge(LucideIcons.badgeCheck, 'Verified'),
                    const SizedBox(width: 20),
                    _trustBadge(LucideIcons.shieldCheck, 'Private'),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
    );
  }

  Widget _trustBadge(IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: ShadcnTheme.mutedForeground,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
}

class _IconLabelField extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;
  const _IconLabelField({required this.icon, required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: ShadcnTheme.mutedForeground),
            const SizedBox(width: 7),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ShadcnTheme.foreground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

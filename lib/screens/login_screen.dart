import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../core/services/auth_service.dart';
import '../core/models/user_role.dart';
import '../core/services/device_service.dart';
import '../core/theme.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  UserRole _selectedRole = UserRole.client;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await AuthService().login(
      _emailController.text,
      _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!response.success) {
      setState(() => _errorMessage = response.message);
      return;
    }

    final data = response.data;
    final userData = (data is Map) ? data['user'] : null;
    if (userData is! Map) {
      setState(() => _errorMessage = 'Invalid server response.');
      return;
    }
    final role = userData['role'];
    final status = userData['shopStatus'];

    if (role == 'BARBER') {
      if (status == 'PENDING') {
        context.go('/pending');
      } else if (status == 'REJECTED') {
        setState(() => _errorMessage = "Your request has been rejected.");
      } else {
        context.go('/dashboard');
      }
    } else {
      context.go('/discover');
    }

    // Fire-and-forget; never block navigation on FCM/Firebase init.
    Future.microtask(() {
      try {
        DeviceService().syncToken();
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
              children: [
                const SizedBox(height: 36), // ← was 40
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: ShadcnTheme.primary,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: ShadcnTheme.shadowMd,
                        ),
                        child: const Icon(LucideIcons.scissors, size: 30, color: Colors.white),
                      ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.8, 0.8)),
                      const SizedBox(height: 12),
                      Text(
                        'SalonTime',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: ShadcnTheme.primary,
                          letterSpacing: -0.8,
                        ),
                      ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
                    ],
                  ),
                ),
                const SizedBox(height: 36), // ← was 48
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back',
                        style: GoogleFonts.inter(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.0,
                          color: ShadcnTheme.foreground,
                        ),
                      ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1, end: 0),
                      const SizedBox(height: 4), // ← was 8
                      Text(
                        'Log in to continue.',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          color: ShadcnTheme.mutedForeground,
                          fontWeight: FontWeight.w500,
                        ),
                      ).animate().fadeIn(delay: 300.ms),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 40), // ← top was 28
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _RoleSelector(
                        selected: _selectedRole,
                        onChanged: (role) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedRole = role);
                        },
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 22), // ← was 28

                      if (_errorMessage != null) ...[
                        _ErrorBanner(message: _errorMessage!),
                        const SizedBox(height: 16),
                      ],

                      _FieldLabel('Email or Phone'),
                      const SizedBox(height: 4),
                      CustomTextField(
                        label: '',
                        hintText: '0550 ......',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                      ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.05, end: 0),
                      const SizedBox(height: 10), // ← was 16
                      _FieldLabel('Password'),
                      const SizedBox(height: 4),
                      CustomTextField(
                        label: '',
                        hintText: '••••••••',
                        controller: _passwordController,
                        isPassword: true,
                      ).animate().fadeIn(delay: 600.ms).slideX(begin: -0.05, end: 0),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () => HapticFeedback.selectionClick(),
                          child: Text(
                            'Forgot password?',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: ShadcnTheme.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24), // ← was 32
                      _PrimaryButton(
                        text: 'Log In',
                        isLoading: _isLoading,
                        onPressed: _handleLogin,
                      ).animate().fadeIn(delay: 750.ms).scale(begin: const Offset(0.98, 0.98)),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Don\'t have an account? ',
                            style: GoogleFonts.inter(
                              color: ShadcnTheme.mutedForeground,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              context.go(_selectedRole == UserRole.barber ? '/register-barber' : '/register-client');
                            },
                            child: Text(
                              "Sign up",
                              style: GoogleFonts.inter(
                                color: ShadcnTheme.primary,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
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

// ──────────────────────────────────────────────
// Sub-widgets
// ──────────────────────────────────────────────

class _RoleSelector extends StatelessWidget {
  final UserRole selected;
  final ValueChanged<UserRole> onChanged;
  const _RoleSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4), // ← was 6
      decoration: BoxDecoration(
        color: ShadcnTheme.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ShadcnTheme.border),
      ),
      child: Row(
        children: [
          _tab(UserRole.client, 'Client', LucideIcons.user),
          _tab(UserRole.barber, 'Salon', LucideIcons.scissors),
        ],
      ),
    );
  }

  Widget _tab(UserRole role, String label, IconData icon) {
    final isSelected = selected == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic, // ← iOS-style easing
          padding: const EdgeInsets.symmetric(vertical: 11), // ← was 12
          decoration: BoxDecoration(
            color: isSelected ? ShadcnTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected ? ShadcnTheme.shadowSm : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : ShadcnTheme.mutedForeground,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: isSelected ? Colors.white : ShadcnTheme.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: ShadcnTheme.foreground,
        letterSpacing: 0.1,
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: ShadcnTheme.destructive.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ShadcnTheme.destructive.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.alertCircle, color: ShadcnTheme.destructive, size: 17),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.inter(
                color: ShadcnTheme.destructive,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String text;
  final bool isLoading;
  final VoidCallback onPressed;
  const _PrimaryButton({required this.text, required this.isLoading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52, // ← was 54, iOS buttons are slightly less tall
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: ShadcnTheme.primary,
          foregroundColor: ShadcnTheme.primaryForeground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(ShadcnTheme.primaryForeground),
                ),
              )
            : Text(
                text,
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}

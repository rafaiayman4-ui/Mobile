import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/services/user_service.dart';
import '../widgets/custom_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final res = await UserService().getMe();
    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _nameController.text = res.data.fullName ?? '';
          _emailController.text = res.data.email ?? '';
          _phoneController.text = res.data.phoneNumber ?? '';
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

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
          'Edit Profile',
          style: GoogleFonts.inter(
            color: ShadcnTheme.foreground,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        shape: Border(bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.4))),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFA12E), strokeWidth: 3))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
          children: [
            const SizedBox(height: 28), // ← was 0 (no top padding in scroll)

            // Avatar
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: ShadcnTheme.primary.withOpacity(0.10),
                      shape: BoxShape.circle,
                      border: Border.all(color: ShadcnTheme.border, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        _nameController.text.isNotEmpty
                            ? _nameController.text[0].toUpperCase()
                            : 'U',
                        style: GoogleFonts.inter(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: ShadcnTheme.primary,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () => HapticFeedback.lightImpact(),
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: ShadcnTheme.primary,
                          shape: BoxShape.circle,
                          boxShadow: ShadcnTheme.shadowSm,
                        ),
                        child: Icon(
                          LucideIcons.camera,
                          color: ShadcnTheme.primaryForeground,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24), // ← was 32

            // Form
            _buildField(
              label: 'Full Name',
              controller: _nameController,
              icon: LucideIcons.user,
              hint: 'e.g. John Doe',
            ),
            const SizedBox(height: 10), // ← was 16
            _buildField(
              label: 'Email',
              controller: _emailController,
              icon: LucideIcons.mail,
              hint: 'amine@example.com',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10), // ← was 16
            _buildField(
              label: 'Phone',
              controller: _phoneController,
              icon: LucideIcons.phone,
              hint: '0555 12 34 56',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 32), // ← was 48

            CustomButton(
              text: _isSaving ? 'Saving...' : 'Save Changes',
              onPressed: _isSaving ? null : () async {
                if (_nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Name is required.')),
                  );
                  return;
                }
                HapticFeedback.mediumImpact();
                setState(() => _isSaving = true);
                final res = await UserService().updateMe({
                  'fullName': _nameController.text.trim(),
                  'phoneNumber': _phoneController.text.trim(),
                });
                if (mounted) {
                  setState(() => _isSaving = false);
                  if (res.success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Profile updated!', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: const Color(0xFF10B981),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(res.message ?? 'Update error.')),
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ShadcnTheme.foreground,
          ),
        ),
        const SizedBox(height: 4), // ← was 8
        Container(
          decoration: BoxDecoration(
            color: ShadcnTheme.fieldFill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ShadcnTheme.border),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: ShadcnTheme.foreground,
            ),
            cursorColor: ShadcnTheme.primary,
            cursorHeight: 18,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                color: ShadcnTheme.mutedForeground.withOpacity(0.5),
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: Icon(icon, size: 17, color: ShadcnTheme.primary),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13), // ← was 16
            ),
          ),
        ),
      ],
    );
  }
}

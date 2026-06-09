import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../core/mock_data.dart';
import '../core/theme.dart';
import '../core/services/auth_service.dart';
import 'package:go_router/go_router.dart';

class RegisterBarberScreen extends StatefulWidget {
  const RegisterBarberScreen({super.key});

  @override
  State<RegisterBarberScreen> createState() => _RegisterBarberScreenState();
}

class _RegisterBarberScreenState extends State<RegisterBarberScreen>
    with SingleTickerProviderStateMixin {
  int _currentStep = 1;
  final int _totalSteps = 3;

  final _shopNameController = TextEditingController();
  final _subdomainController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _websiteController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _selectedCity;
  final _districtController = TextEditingController();
  final _descriptionController = TextEditingController();
  int _chairs = 1;
  final List<String> _selectedSpecialties = [];

  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  void _nextStep() {
    if (_currentStep == 1) {
      if (_shopNameController.text.trim().isEmpty ||
          _ownerNameController.text.trim().isEmpty ||
          _emailController.text.trim().isEmpty ||
          _passwordController.text.isEmpty) {
        _showError('Please fill in all identity fields.');
        return;
      }
    } else if (_currentStep == 2) {
      if (_selectedCity == null || _districtController.text.trim().isEmpty) {
        _showError('City and district are required.');
        return;
      }
    }

    HapticFeedback.lightImpact();
    _animController.reset();
    setState(() => _currentStep++);
    _animController.forward();
  }

  void _prevStep() {
    HapticFeedback.lightImpact();
    _animController.reset();
    setState(() => _currentStep--);
    _animController.forward();
  }

  bool _isLoading = false;

  Future<void> _submit() async {
    HapticFeedback.mediumImpact();
    setState(() => _isLoading = true);
    final res = await AuthService().registerBarber({
      'fullName': _ownerNameController.text,
      'email': _emailController.text,
      'password': _passwordController.text,
      'shopName': _shopNameController.text,
      'phoneNumber': _phoneController.text,
      'city': _selectedCity ?? 'Alger',
      'district': _districtController.text,
      'bio': _descriptionController.text,
      'chairs': _chairs,
      'specialties': _selectedSpecialties,
    });
    if (mounted) {
      setState(() => _isLoading = false);
      if (res.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        context.go('/pending');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Error')));
      }
    }
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _subdomainController.dispose();
    _ownerNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _descriptionController.dispose();
    _districtController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  static const _stepTitles = ['Identity', 'Location', 'Summary'];
  static const _stepIcons = [LucideIcons.scissors, LucideIcons.mapPin, LucideIcons.check];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20), // ← was fromLTRB(24,20,24,32)
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress bar
                  Row(
                    children: List.generate(_totalSteps, (i) {
                      final active = i < _currentStep;
                      return Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          margin: EdgeInsets.only(right: i < _totalSteps - 1 ? 6 : 0),
                          height: 3, // ← was 4
                          decoration: BoxDecoration(
                            color: active ? ShadcnTheme.accent : ShadcnTheme.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ).animate().fadeIn().slideX(begin: -0.1, end: 0),
                  const SizedBox(height: 20), // ← was 32

                  Row(
                    children: [
                      Container(
                        width: 48, // ← was 56
                        height: 48,
                        decoration: BoxDecoration(
                          color: ShadcnTheme.accent.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Icon(
                            _stepIcons[_currentStep - 1],
                            color: ShadcnTheme.accent,
                            size: 24,
                          ),
                        ),
                      ).animate(key: ValueKey('step_icon_$_currentStep')).fadeIn().scale(),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'STEP $_currentStep OF $_totalSteps',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: ShadcnTheme.accent,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                          Text(
                            _stepTitles[_currentStep - 1],
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              color: ShadcnTheme.foreground,
                            ),
                          ),
                        ],
                      ),
                      if (_currentStep > 1) ...[
                        const Spacer(),
                        GestureDetector(
                          onTap: _prevStep,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: ShadcnTheme.muted,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              LucideIcons.chevronLeft,
                              size: 18,
                              color: ShadcnTheme.foreground,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // ── Body ──
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      if (_currentStep == 1) _buildStep1(),
                      if (_currentStep == 2) _buildStep2(),
                      if (_currentStep == 3) _buildStep3(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            // ── Bottom CTA ──
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: SizedBox(
                width: double.infinity,
                height: 52, // ← was 60
                child: ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : (_currentStep < _totalSteps ? _nextStep : _submit),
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
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentStep < _totalSteps ? 'Next' : 'Submit my request',
                              style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            if (_currentStep < _totalSteps) ...[
                              const SizedBox(width: 8),
                              const Icon(LucideIcons.arrowRight, size: 16),
                            ],
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Step 1: Identity ──
  Widget _buildStep1() {
    return Column(
      children: [
        _IconLabelField(
          icon: LucideIcons.home,
          label: 'Shop Name',
          child: CustomTextField(
            label: '',
            controller: _shopNameController,
            hintText: 'ex: Golden Cuts',
          ),
        ),
        const SizedBox(height: 10), // ← was 16
        _IconLabelField(
          icon: LucideIcons.link,
          label: 'Subdomain (.salontime.com)',
          child: Stack(
            alignment: Alignment.centerRight,
            children: [
              CustomTextField(
                label: '',
                controller: _subdomainController,
                hintText: 'golden-cuts',
              ),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: ShadcnTheme.muted,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    '.salontime.com',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: ShadcnTheme.mutedForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Section divider
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 18), // ← was vertical:24
          child: Row(
            children: [
              const Expanded(child: Divider(color: Color(0xFFF0F0F0))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'CONTACT',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFFCBD5E1),
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: Color(0xFFF0F0F0))),
            ],
          ),
        ),

        _IconLabelField(
          icon: LucideIcons.user,
          label: 'Owner Name',
          child: CustomTextField(
            label: '',
            controller: _ownerNameController,
            hintText: 'Your full name',
          ),
        ),
        const SizedBox(height: 10), // ← was 16
        _IconLabelField(
          icon: LucideIcons.mail,
          label: 'Email',
          child: CustomTextField(
            label: '',
            controller: _emailController,
            hintText: 'contact@salon.com',
            keyboardType: TextInputType.emailAddress,
          ),
        ),
        const SizedBox(height: 10), // ← was 16
        _IconLabelField(
          icon: LucideIcons.phone,
          label: 'Phone',
          child: CustomTextField(
            label: '',
            controller: _phoneController,
            hintText: '0550 ......',
            keyboardType: TextInputType.phone,
          ),
        ),
        const SizedBox(height: 10),
        _IconLabelField(
          icon: LucideIcons.lock,
          label: 'Password',
          child: CustomTextField(
            label: '',
            controller: _passwordController,
            hintText: '••••••••',
            isPassword: true,
          ),
        ),
      ],
    );
  }

  // ── Step 2: Location ──
  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Location',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: ShadcnTheme.foreground,
          ),
        ),
        const SizedBox(height: 12), // ← was 16
        Text(
          'City',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ShadcnTheme.foreground,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: ShadcnTheme.fieldFill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ShadcnTheme.border),
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedCity,
            items: algerianCities
                .map((c) => DropdownMenuItem(
                      value: c,
                      child: Text(
                        c,
                        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    ))
                .toList(),
            onChanged: (v) {
              HapticFeedback.selectionClick();
              setState(() => _selectedCity = v);
            },
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            ),
          ),
        ),
        const SizedBox(height: 10), // ← was 16
        _IconLabelField(
          label: 'District / Address',
          icon: LucideIcons.mapPin,
          child: CustomTextField(
            label: '',
            controller: _districtController,
            hintText: 'ex: Hydra, Alger',
          ),
        ),
        const SizedBox(height: 10), // ← was 16
        _IconLabelField(
          label: 'Shop Description',
          icon: LucideIcons.info,
          child: CustomTextField(
            label: '',
            controller: _descriptionController,
            hintText: 'Brief description of your shop...',
          ),
        ),

        const SizedBox(height: 24), // ← was 32
        Text(
          'Capacity',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: ShadcnTheme.foreground,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Number of available chairs',
          style: GoogleFonts.inter(fontSize: 13, color: ShadcnTheme.mutedForeground),
        ),
        const SizedBox(height: 10), // ← was 16
        Row(
          children: List.generate(5, (i) {
            final n = i + 1;
            final selected = _chairs == n;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 4 ? 7 : 0),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _chairs = n);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    height: 48, // ← was 52
                    decoration: BoxDecoration(
                      color: selected ? ShadcnTheme.primary : ShadcnTheme.fieldFill,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? ShadcnTheme.primary : ShadcnTheme.border,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$n',
                          style: GoogleFonts.inter(
                            color: selected ? Colors.white : ShadcnTheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        if (selected)
                          const Icon(LucideIcons.check, size: 9, color: Color(0xFFFFA12E)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),

        const SizedBox(height: 24), // ← was 32
        Text(
          'Specialties',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: ShadcnTheme.foreground,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Select the services offered',
          style: GoogleFonts.inter(fontSize: 13, color: ShadcnTheme.mutedForeground),
        ),
        const SizedBox(height: 10), // ← was 16
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: mockSpecialties.map((s) {
            final selected = _selectedSpecialties.contains(s);
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  if (selected) {
                    _selectedSpecialties.remove(s);
                  } else {
                    _selectedSpecialties.add(s);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  color: selected ? ShadcnTheme.accent : ShadcnTheme.fieldFill,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? ShadcnTheme.accent : ShadcnTheme.border,
                  ),
                ),
                child: Text(
                  s,
                  style: GoogleFonts.inter(
                    color: selected ? Colors.white : ShadcnTheme.foreground,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Step 3: Summary ──
  Widget _buildStep3() {
    return Column(
      children: [
        // Success banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF185C5C), Color(0xFF1A2E40)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFA12E).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(LucideIcons.check, color: Color(0xFFFFA12E), size: 26),
              ),
              const SizedBox(height: 10),
              Text(
                'Everything is ready!',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your request will be reviewed\nby our team within 24–48h.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.65),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SummaryTable(
          title: 'Shop Identity',
          rows: [
            _SummaryRow('Shop', _shopNameController.text),
            _SummaryRow('Domain', '${_subdomainController.text}.salontime.com'),
            _SummaryRow('Owner', _ownerNameController.text),
            _SummaryRow('Email', _emailController.text),
            _SummaryRow('Phone', _phoneController.text),
          ],
        ),
        const SizedBox(height: 10),
        _SummaryTable(
          title: 'Location',
          rows: [
            _SummaryRow('City', _selectedCity ?? '—'),
            _SummaryRow('District', _districtController.text.isEmpty ? '—' : _districtController.text),
            _SummaryRow('Chairs', '$_chairs'),
          ],
        ),
        const SizedBox(height: 10),
        if (_selectedSpecialties.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ShadcnTheme.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Specialties',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ShadcnTheme.foreground,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 6,
                  children: _selectedSpecialties
                      .map((s) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFA12E).withOpacity(0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              s,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: const Color(0xFFFFA12E),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ─────────────────── Shared Widgets ───────────────────

class _IconLabelField extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Widget child;
  const _IconLabelField({super.key, required this.label, this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: ShadcnTheme.primary),
              const SizedBox(width: 6),
            ],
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

class _SummaryRow {
  final String label;
  final String value;
  const _SummaryRow(this.label, this.value);
}

class _SummaryTable extends StatelessWidget {
  final String title;
  final List<_SummaryRow> rows;
  const _SummaryTable({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ShadcnTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: ShadcnTheme.foreground,
              ),
            ),
          ),
          Divider(height: 1, color: ShadcnTheme.border.withOpacity(0.5)),
          ...rows.asMap().entries.map((entry) {
            final isLast = entry.key == rows.length - 1;
            final row = entry.value;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                        bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.3)),
                      ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    row.label,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: ShadcnTheme.mutedForeground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      row.value.isEmpty ? '—' : row.value,
                      textAlign: TextAlign.end,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: ShadcnTheme.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

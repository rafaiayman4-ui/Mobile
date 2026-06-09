import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../core/models/appointment_model.dart';
import '../core/services/appointment_service.dart';
import 'package:intl/intl.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final String appointmentId;
  const BookingConfirmationScreen({super.key, required this.appointmentId});

  @override
  State<BookingConfirmationScreen> createState() => _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  bool _isLoading = true;
  AppointmentModel? _appointment;

  @override
  void initState() {
    super.initState();
    _fetchBooking();
  }

  Future<void> _fetchBooking() async {
    final res = await AppointmentService().getById(widget.appointmentId);
    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _appointment = res.data as AppointmentModel;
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

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            children: [
              const Spacer(),
              // Achievement/Success Visual
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: ShadcnTheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: ShadcnTheme.primary.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(LucideIcons.check, size: 40, color: ShadcnTheme.primaryForeground),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'Booking confirmed!',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                  color: ShadcnTheme.foreground,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Your slot has been successfully booked. You will receive a reminder 1h before your session.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: ShadcnTheme.mutedForeground,
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 32),

              // Summary card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: ShadcnTheme.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
                  boxShadow: ShadcnTheme.shadowSm,
                ),
                child: Column(
                  children: [
                    _InfoRow(LucideIcons.calendar, 'Date', _appointment != null ? DateFormat('dd MMMM', 'en_US').format(_appointment!.startTime) : '-'),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(height: 1, color: Color(0xFFE8E8E8)),
                    ),
                    _InfoRow(LucideIcons.clock, 'Time', _appointment != null ? DateFormat('HH:mm').format(_appointment!.startTime) : '-'),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(height: 1, color: Color(0xFFE8E8E8)),
                    ),
                    _InfoRow(LucideIcons.mapPin, 'Location', _appointment?.shopName ?? 'Shop'),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => context.go('/home'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ShadcnTheme.primary,
                    foregroundColor: ShadcnTheme.primaryForeground,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    elevation: 0,
                  ),
                  child: Text(
                    'BACK TO HOME',
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/my-bookings'),
                child: Text(
                  'View my bookings',
 Sands of Time
                  style: GoogleFonts.inter(
                    color: ShadcnTheme.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFFFA12E)),
        const SizedBox(width: 12),
        Text(
          label,
          style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13, color: ShadcnTheme.mutedForeground),
        ),
        const Spacer(),
        Text(
          value,
          style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 14, color: ShadcnTheme.foreground),
        ),
      ],
    );
  }
}


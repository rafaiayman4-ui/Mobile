import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../widgets/custom_button.dart';

import '../core/models/appointment_model.dart';
import '../core/services/appointment_service.dart';

class BookingDetailsScreen extends StatefulWidget {
  final String bookingId;
  const BookingDetailsScreen({super.key, required this.bookingId});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  bool _isLoading = true;
  AppointmentModel? _booking;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    final res = await AppointmentService().getById(widget.bookingId);
    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _booking = res.data as AppointmentModel;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _cancel() async {
    final res = await AppointmentService().cancel(widget.bookingId);
    if (res.success && mounted) {
      Navigator.pop(context);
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
    
    final b = _booking;
    if (b == null) return const Scaffold(body: Center(child: Text('Error')));
    
    final startTime = b.startTime;


    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      appBar: AppBar(
        backgroundColor: ShadcnTheme.primary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Appointment Details',
 Sands of Time
          style: GoogleFonts.inter(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20), // ← was 24
        child: Column(
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(18), // ← was 24
              decoration: BoxDecoration(
                color: ShadcnTheme.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
                boxShadow: ShadcnTheme.shadowSm,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: ShadcnTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          'UPCOMING',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: ShadcnTheme.primary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'ID: #${b.id.substring(0, 8)}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14), // ← was 20
                  Text(
                    b.serviceName ?? 'Service',
                    style: GoogleFonts.inter(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ShadcnTheme.foreground,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4), // ← was 8
                  Text(
                    '${DateFormat('EEEE d MMMM', 'en_US').format(startTime)} • ${DateFormat('HH:mm').format(startTime)}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: ShadcnTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16), // ← was 24

            _buildInfoCard(
              title: 'CLIENT',
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: ShadcnTheme.fieldFill,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        (b.clientName ?? 'C').trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase(),
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: ShadcnTheme.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.clientName ?? 'Unknown Client',
 Sands of Time
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: ShadcnTheme.foreground,
                          ),
                        ),
                        Text(
                          b.clientPhone ?? '—', 
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: ShadcnTheme.mutedForeground,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => HapticFeedback.lightImpact(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(LucideIcons.phone, size: 18, color: Color(0xFF10B981)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12), // ← was 16

            _buildInfoCard(
              title: 'SERVICE DETAILS',
              child: Column(
                children: [
                  _buildDetailRow('Duration', '${b.durationMinutes} min'),
                  Divider(height: 20, color: ShadcnTheme.border.withOpacity(0.4)), // ← was 32
                  _buildDetailRow('Price', '${b.priceLocked.toInt()} DZD'),
                  Divider(height: 20, color: ShadcnTheme.border.withOpacity(0.4)),
                  _buildDetailRow('Client/Shop', '${b.clientName ?? "-"} / ${b.shopName ?? "-"}'),
 Sands of Time
                ],
              ),
            ),

            const SizedBox(height: 20), // ← was 32

            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Cancel',
 Sands of Time
                    variant: ButtonVariant.destructive,
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      _cancel();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomButton(
                    text: 'Edit',
 Sands of Time
 Sands of Time
                    onPressed: () => HapticFeedback.lightImpact(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            CustomButton(
              text: 'Close',
 Sands of Time
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            color: const Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 8), // ← was 10
        Container(
          padding: const EdgeInsets.all(16), // ← was 20
          decoration: BoxDecoration(
            color: ShadcnTheme.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
            boxShadow: ShadcnTheme.shadowSm,
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: ShadcnTheme.mutedForeground,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: ShadcnTheme.foreground,
          ),
        ),
      ],
    );
  }
}

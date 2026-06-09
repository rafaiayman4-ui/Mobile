import 'package:flutter/material.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/theme.dart';
import '../core/models/appointment_model.dart';
import '../core/services/appointment_service.dart';

class BarberBookingsScreen extends StatefulWidget {
  const BarberBookingsScreen({super.key});

  @override
  State<BarberBookingsScreen> createState() => _BarberBookingsScreenState();
}

class _BarberBookingsScreenState extends State<BarberBookingsScreen> {
  bool _isLoading = true;
  List<AppointmentModel> _bookings = [];

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final res = await AppointmentService().getShopBookings(today);
    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _bookings = (res.data as List).cast<AppointmentModel>();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = _bookings.where((b) => b.status == 'COMPLETED').length;
    final upcoming = _bookings.where((b) => b.status == 'UPCOMING' || b.status == 'CONFIRMED').length;
    final totalRevenue = _bookings
        .where((b) => b.status == 'COMPLETED')
        .fold<double>(0, (sum, b) => sum + b.priceLocked);

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      appBar: AppBar(
        backgroundColor: ShadcnTheme.primary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 24,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'History & Stats',
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -0.4,
              ),
            ),
            Text(
              '${_bookings.length} recorded activities',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: Colors.white.withOpacity(0.65),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: const Icon(LucideIcons.download, size: 19, color: Colors.white),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats Grid
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16), // ← was (24,20,24,24)
            child: Row(
              children: [
                _StatCard(
                  value: '$upcoming',
                  label: 'Upcoming',
                  icon: LucideIcons.calendar,
                  color: ShadcnTheme.accent,
                ),
                const SizedBox(width: 10),
                _StatCard(
                  value: '$completed',
                  label: 'Completed',
                  icon: LucideIcons.checkCircle,
                  color: const Color(0xFF10B981),
                ),
                const SizedBox(width: 10),
                _StatCard(
                  value: '${totalRevenue.toInt()}',
                  label: 'DZD',
                  icon: LucideIcons.banknote,
                  color: const Color(0xFF3B82F6),
                ),
              ],
            ),
          ),

          // Section Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'RECENT BOOKINGS',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                const Spacer(),
                Icon(LucideIcons.listFilter, size: 13, color: const Color(0xFF94A3B8)),
              ],
            ),
          ),
          const SizedBox(height: 10), // ← was 16

          Expanded(
            child: _isLoading 
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFA12E), strokeWidth: 3))
                : _bookings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: ShadcnTheme.fieldFill,
                            shape: BoxShape.circle,
                            border: Border.all(color: ShadcnTheme.border),
                          ),
                          child: Icon(LucideIcons.calendarX, size: 28, color: ShadcnTheme.border),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'No appointments',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ShadcnTheme.foreground,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _bookings.length,
                    itemBuilder: (context, index) {
                      final booking = _bookings[index];
                      final statusColor = _statusColor(booking.status);
                      final statusLabel = _statusLabel(booking.status);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10), // ← was 12
                        padding: const EdgeInsets.all(16), // ← was 20
                        decoration: BoxDecoration(
                          color: ShadcnTheme.card,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
                          boxShadow: ShadcnTheme.shadowSm,
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(LucideIcons.user, size: 17, color: statusColor),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        booking.serviceName ?? 'Service',
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                          color: ShadcnTheme.foreground,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        booking.clientName ?? '#Client-${booking.id.substring(0, 4).toUpperCase()}',
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          color: ShadcnTheme.mutedForeground,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${booking.priceLocked.toInt()} DZD',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                        color: ShadcnTheme.foreground,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Text(
                                        statusLabel.toUpperCase(),
                                        style: GoogleFonts.inter(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: statusColor,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Divider(height: 16, color: ShadcnTheme.border.withOpacity(0.4)), // ← was 24
                            Row(
                              children: [
                                Icon(LucideIcons.calendar, size: 11, color: const Color(0xFF94A3B8)),
                                const SizedBox(width: 5),
                                Text(
                                  DateFormat('d MMMM yyyy', 'en_US').format(booking.startTime),
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: ShadcnTheme.mutedForeground,
                                  ),
                                ),
                                const Spacer(),
                                Icon(LucideIcons.clock, size: 11, color: const Color(0xFF94A3B8)),
                                const SizedBox(width: 5),
                                Text(
                                  DateFormat('HH:mm').format(booking.startTime),
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: ShadcnTheme.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED': return const Color(0xFF10B981);
      case 'UPCOMING': 
      case 'CONFIRMED': return const Color(0xFFFFA12E);
      case 'CANCELLED': return const Color(0xFFEF4444);
      default: return const Color(0xFF94A3B8);
    }
  }

  String _statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'COMPLETED': return 'Completed';
      case 'UPCOMING': 
      case 'CONFIRMED': return 'Upcoming';
      case 'CANCELLED': return 'Cancelled';
      default: return status;
    }
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({required this.value, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16), // ← was (16,20)
        decoration: BoxDecoration(
          color: ShadcnTheme.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
          boxShadow: ShadcnTheme.shadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(icon, size: 13, color: color),
                ),
                const SizedBox(width: 7),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: ShadcnTheme.foreground,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label.toUpperCase(),
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: ShadcnTheme.mutedForeground,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import 'package:intl/intl.dart';
import '../core/services/appointment_service.dart';
import '../core/models/appointment_model.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  bool _isLoading = true;
  List<AppointmentModel> _upcoming = [];
  List<AppointmentModel> _past = [];

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    setState(() => _isLoading = true);
    final res = await AppointmentService().getMyBookings();
    if (mounted) {
      if (res.success && res.data != null) {
        final List<AppointmentModel> all = (res.data as List).cast<AppointmentModel>();
        setState(() {
          _upcoming = all.where((a) => a.status == 'UPCOMING' || a.status == 'CONFIRMED').toList();
          _past = all.where((a) => a.status == 'COMPLETED' || a.status == 'CANCELLED').toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${res.message}')));
      }
    }
  }

  Future<void> _cancelAppointment(String id) async {
    final res = await AppointmentService().cancel(id);
    if (!res.success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${res.message}')));
    } else {
      _fetchAppointments();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Widget build(BuildContext context) {

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: ShadcnTheme.background,
        appBar: AppBar(
          backgroundColor: ShadcnTheme.primary,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          title: Text(
            'My Bookings',
            style: GoogleFonts.inter(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
          ),
          bottom: TabBar(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white.withOpacity(0.55),
            indicatorColor: ShadcnTheme.accent,
            indicatorWeight: 2.5,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 0.4),
            unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13),
            tabs: const [
              Tab(text: 'UPCOMING'),
              Tab(text: 'HISTORY'),
            ],
          ),
        ),
        body: _isLoading && _upcoming.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFFFFA12E), strokeWidth: 2.5),
              )
            : TabBarView(
                physics: const BouncingScrollPhysics(),
                children: [
                  _buildList(_upcoming, true),
                  _buildList(_past, false),
                ],
              ),
      ),
    );
  }

  Widget _buildList(List<dynamic> items, bool isUpcoming) {
    if (items.isEmpty) {
      return Center(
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
              child: Icon(LucideIcons.calendarOff, size: 28, color: ShadcnTheme.border),
            ),
            const SizedBox(height: 16), // ← was 24
            Text(
              isUpcoming ? 'No upcoming appointments' : 'No history',
              style: GoogleFonts.inter(
                color: ShadcnTheme.primary,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isUpcoming
                  ? 'Your future sessions will appear here.'
                  : 'Your past appointments will appear here.',
              style: GoogleFonts.inter(
                color: const Color(0xFF94A3B8),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFFFFA12E),
      onRefresh: () => _fetchAppointments(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40), // ← was 24
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 10), // ← was 16
            padding: const EdgeInsets.all(16), // ← was 20
            decoration: BoxDecoration(
              color: ShadcnTheme.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
              boxShadow: ShadcnTheme.shadowSm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.shopName ?? 'Shop',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: ShadcnTheme.foreground,
                          letterSpacing: -0.4,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${item.price.toInt()} DZD',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: ShadcnTheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3), // ← was 6
                Text(
                  '${item.serviceName ?? ''} • ${item.clientName ?? "Barber"}',
                  style: GoogleFonts.inter(
                    color: ShadcnTheme.mutedForeground,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14), // ← was 20
                  child: Divider(height: 1, color: ShadcnTheme.border.withOpacity(0.4)),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8), // ← was 10
                      decoration: BoxDecoration(
                        color: ShadcnTheme.muted,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(LucideIcons.calendar, size: 15, color: ShadcnTheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE d MMMM', 'en_US').format(item.startTime),
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: ShadcnTheme.primary,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          DateFormat('HH:mm').format(item.startTime),
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: const Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (isUpcoming)
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          _cancelAppointment(item.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.inter(
                              color: const Color(0xFFEF4444),
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    if (!isUpcoming && item.status == 'COMPLETED')
                      GestureDetector(
                        onTap: () async {
                          HapticFeedback.lightImpact();
                          final result = await context.push('/review/${item.id}', extra: {
                            'shopName': item.shopName,
                          });
                          if (result == true) _fetchAppointments();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: ShadcnTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.star, size: 12, color: ShadcnTheme.primary),
                              const SizedBox(width: 4),
                              Text(
                                'Review',
                                style: GoogleFonts.inter(
                                  color: ShadcnTheme.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(delay: (index * 80).ms).slideY(begin: 0.1, end: 0);
        },
      ),
    );
  }
}

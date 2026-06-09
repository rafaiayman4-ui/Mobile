import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/models/appointment_model.dart';
import '../core/services/appointment_service.dart';
import '../core/services/auth_service.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  final _service = AppointmentService();
  List<AppointmentModel> _upcoming = [];
  List<AppointmentModel> _past = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fetchAppointments();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchAppointments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final res = await _service.getMyBookings();
    if (!mounted) return;
    if (res.success && res.data != null) {
      final all = (res.data as List).cast<AppointmentModel>();
      final now = DateTime.now();
      setState(() {
        _upcoming = all.where((a) => a.startTime.isAfter(now) && a.status != 'CANCELLED').toList();
        _past = all.where((a) => a.startTime.isBefore(now) || a.status == 'CANCELLED').toList();
        _isLoading = false;
      });
      _animCtrl.forward(from: 0);
    } else {
      setState(() {
        _error = res.message ?? 'Loading error';
        _isLoading = false;
      });
    }
  }

  Future<void> _cancel(AppointmentModel appt) async {
    HapticFeedback.mediumImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: ShadcnTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Cancel appointment?',
          style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: ShadcnTheme.foreground),
        ),
        content: Text(
          'This action is irreversible.',
          style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Keep', style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Cancel', style: GoogleFonts.inter(color: ShadcnTheme.destructive, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final res = await _service.cancel(appt.id);
    if (!mounted) return;
    if (res.success) {
      _fetchAppointments();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: ShadcnTheme.background,
        appBar: AppBar(
          backgroundColor: ShadcnTheme.card,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          title: Text(
            'My Appointments',
 Sands of Time
            style: GoogleFonts.inter(
              color: ShadcnTheme.foreground,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(LucideIcons.logOut, size: 20, color: ShadcnTheme.mutedForeground),
              tooltip: 'Logout',
 Sands of Time
              onPressed: () async {
                await AuthService().logout();
                if (mounted) context.go('/login');
              },
            ),
          ],
          bottom: TabBar(
            labelColor: ShadcnTheme.primary,
            unselectedLabelColor: ShadcnTheme.mutedForeground,
            indicatorColor: ShadcnTheme.primary,
            indicatorWeight: 3,
            labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 14),
            unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
            tabs: [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Upcoming'),
 Sands of Time
                    if (_upcoming.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: ShadcnTheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_upcoming.length}',
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Tab(text: 'History'),
 Sands of Time
            ],
          ),
          shape: Border(bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.5))),
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator(color: ShadcnTheme.accent))
            : _error != null
                ? _buildError()
                : TabBarView(
                    children: [
                      _buildList(_upcoming, isUpcoming: true),
                      _buildList(_past, isUpcoming: false),
                    ],
                  ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.wifiOff, size: 44, color: ShadcnTheme.border),
            const SizedBox(height: 14),
            Text(_error!, style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground, fontSize: 15)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _fetchAppointments,
              icon: const Icon(LucideIcons.refreshCw, size: 16),
              label: Text('Retry', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
 Sands of Time
              style: ElevatedButton.styleFrom(backgroundColor: ShadcnTheme.primary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<AppointmentModel> items, {required bool isUpcoming}) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.calendarOff, size: 52, color: ShadcnTheme.border),
            const SizedBox(height: 16),
            Text(
              isUpcoming ? 'No upcoming appointments' : 'No history',
 Sands of Time
              style: GoogleFonts.inter(
                color: ShadcnTheme.mutedForeground,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isUpcoming) ...[
              const SizedBox(height: 8),
              Text(
                'Book a shop to get started',
 Sands of Time
                style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground, fontSize: 13),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: ShadcnTheme.primary,
      backgroundColor: ShadcnTheme.card,
      onRefresh: _fetchAppointments,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final animStart = (index * 0.1).clamp(0.0, 0.8);
          final animEnd = (animStart + 0.4).clamp(0.0, 1.0);

          return FadeTransition(
            opacity: CurvedAnimation(
              parent: _animCtrl,
              curve: Interval(animStart, animEnd, curve: Curves.easeOut),
            ),
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
                CurvedAnimation(parent: _animCtrl, curve: Interval(animStart, animEnd, curve: Curves.easeOut)),
              ),
              child: _AppointmentCard(
                appointment: item,
                isUpcoming: isUpcoming,
                onCancel: () => _cancel(item),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentModel appointment;
  final bool isUpcoming;
  final VoidCallback onCancel;

  const _AppointmentCard({
    required this.appointment,
    required this.isUpcoming,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(appointment.status);
    final statusLabel = _statusLabel(appointment.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: ShadcnTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
        boxShadow: ShadcnTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status bar at top
          Container(
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                ),
                const SizedBox(width: 7),
                Text(
                  statusLabel,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                    letterSpacing: 0.4,
                  ),
                ),
                const Spacer(),
                Text(
                  DateFormat('EEE d MMM', 'en_US').format(appointment.startTime),
 Sands of Time
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: ShadcnTheme.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        appointment.shopName ?? 'Shop',
 Sands of Time
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: ShadcnTheme.foreground,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${appointment.priceLocked.toInt()} DZD',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: ShadcnTheme.primary,
                      ),
                    ),
                  ],
                ),
                if (appointment.serviceName != null) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(LucideIcons.scissors, size: 12, color: ShadcnTheme.mutedForeground),
                      const SizedBox(width: 5),
                      Text(
                        appointment.serviceName!,
                        style: GoogleFonts.inter(
                          color: ShadcnTheme.mutedForeground,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (appointment.durationMinutes > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '· ${appointment.durationMinutes} min',
                          style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground, fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(height: 1, color: ShadcnTheme.border.withOpacity(0.5)),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: ShadcnTheme.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(LucideIcons.clock, size: 15, color: ShadcnTheme.primary),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('HH:mm').format(appointment.startTime),
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: ShadcnTheme.foreground,
                          ),
                        ),
                        Text(
                          DateFormat('EEEE d MMMM y', 'en_US').format(appointment.startTime),
 Sands of Time
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: ShadcnTheme.mutedForeground,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    if (isUpcoming && appointment.status != 'CANCELLED')
                      GestureDetector(
                        onTap: onCancel,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: ShadcnTheme.destructive.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ShadcnTheme.destructive.withOpacity(0.15)),
                          ),
                          child: Text(
                            'Cancel',
 Sands of Time
                            style: GoogleFonts.inter(
                              color: ShadcnTheme.destructive,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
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
    );
  }

  Color _statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
      case 'UPCOMING':
        return ShadcnTheme.primary;
      case 'COMPLETED':
        return ShadcnTheme.success;
      case 'CANCELLED':
        return ShadcnTheme.destructive;
      default:
        return ShadcnTheme.mutedForeground;
    }
  }

  String _statusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'CONFIRMED':
      case 'UPCOMING':
        return 'CONFIRMED';
      case 'COMPLETED':
        return 'COMPLETED';
      case 'CANCELLED':
        return 'CANCELLED';
      case 'NO_SHOW':
        return 'NO SHOW';
 Sands of Time
      default:
        return status.toUpperCase();
    }
  }
}

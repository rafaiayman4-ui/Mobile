import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/services/dashboard_service.dart';
import '../core/services/appointment_service.dart';
import '../core/services/shop_service.dart';
import '../core/models/dashboard_stats_model.dart';
import '../core/models/appointment_model.dart';

class _Accent {
  static const blue   = Color(0xFF3B82F6);
  static const indigo = Color(0xFF6366F1);
  static const amber  = Color(0xFFFFA12E);
  static const emerald = Color(0xFF10B981);
  static const rose   = Color(0xFFF43F5E);
  static const slate  = Color(0xFF797979);
}

class BarberDashboardScreen extends StatefulWidget {
  const BarberDashboardScreen({super.key});

  @override
  State<BarberDashboardScreen> createState() => _BarberDashboardScreenState();
}

class _BarberDashboardScreenState extends State<BarberDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _fetchStats();
  }

  bool _isLoading = true;
  DashboardStatsModel? _stats;
  String? _errorMessage;

  Future<void> _fetchStats() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final res = await DashboardService().getStats();
    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _stats = res.data as DashboardStatsModel;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = res.message ?? "Could not load dashboard";
        });
      }
    }
  }

  Future<void> _markComplete(String appointmentId) async {
    final res = await AppointmentService().complete(appointmentId);
    if (res.success) {
      _fetchStats();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Cound not complete')));
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _Accent.blue))
          : _stats == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.alertCircle, size: 48, color: _Accent.rose),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage ?? "Loading error",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () => context.push('/barber/shop-settings'),
                          style: ElevatedButton.styleFrom(backgroundColor: _Accent.blue),
                          child: const Text('Manage my subscription', style: TextStyle(color: Colors.white)),
                        )
                      ],
                    ),
                  ),
                )
              : CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28), // ← was (20,24,20,32)
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatusBanner().animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                        const SizedBox(height: 24), // ← was 32
                        _buildSectionHeader('Today\'s Performance', null),
                        const SizedBox(height: 10), // ← was 16
                        _buildStatsGrid(_stats!),
                        const SizedBox(height: 24), // ← was 32
                        _buildSectionHeader('Today\'s Bookings', _stats!.recentAppointments.length.toString()),
                        const SizedBox(height: 10),
                        _buildBookingsList(_stats!.recentAppointments),
                        const SizedBox(height: 24),
                        _buildSectionHeader('Popular Services', null),
                        const SizedBox(height: 10),
                        _buildTopServicesCard(_stats!),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildAppBar() {
    final now = DateTime.now();
    final hour = now.hour;
    String greeting = 'Good Morning';
    if (hour >= 18) greeting = 'Good Evening';
    else if (hour >= 12) greeting = 'Good Afternoon';

    return SliverAppBar(
      expandedHeight: 110, // ← was 120
      pinned: true,
      backgroundColor: ShadcnTheme.primary,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: const EdgeInsets.only(left: 20, bottom: 14),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: GoogleFonts.inter(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              DateFormat('EEEE d MMMM', 'en_US').format(now),
              style: GoogleFonts.inter(
                color: Colors.white.withOpacity(0.65),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              context.push('/barber-profile');
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
              ),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: Colors.white.withOpacity(0.1),
                child: const Icon(LucideIcons.user, size: 17, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _toggleStatus() async {
    if (_stats == null) return;
    final newStatus = !_stats!.isOpen;
    HapticFeedback.mediumImpact();
    
    final res = await ShopService().toggleStatus(newStatus);
    if (res.success) {
      _fetchStats(); // Refresh
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Cound not update status')));
    }
  }

  Widget _buildStatusBanner() {
    final isOpen = _stats?.isOpen ?? false;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // ← was all(20)
      decoration: BoxDecoration(
        color: ShadcnTheme.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
        boxShadow: ShadcnTheme.shadowSm,
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ScaleTransition(
                scale: Tween(begin: 1.0, end: 1.5).animate(
                  CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
                ),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: (isOpen ? _Accent.emerald : _Accent.rose).withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: isOpen ? _Accent.emerald : _Accent.rose, shape: BoxShape.circle),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Shop Status',
                style: GoogleFonts.inter(
                  color: ShadcnTheme.mutedForeground,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                isOpen ? 'Active now' : 'Shop Closed',
                style: GoogleFonts.inter(
                  color: ShadcnTheme.foreground,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: _toggleStatus,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: ShadcnTheme.fieldFill,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ShadcnTheme.border),
              ),
              child: Text(
                'Edit',
                style: GoogleFonts.inter(color: ShadcnTheme.primary, fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String? badge) {
    return Row(
      children: [
        Text(
          title.toUpperCase(),
          style: GoogleFonts.inter(
            color: ShadcnTheme.mutedForeground,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        if (badge != null) ...[
          const SizedBox(width: 7),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: ShadcnTheme.fieldFill,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badge,
              style: GoogleFonts.inter(
                color: ShadcnTheme.mutedForeground,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatsGrid(DashboardStatsModel stats) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.4,
      crossAxisSpacing: 10, // ← was 12
      mainAxisSpacing: 10,
      children: [
        _buildStatCard('Revenue', '${stats.revenueToday} DZD', LucideIcons.banknote, _Accent.emerald, '+12%', true)
            .animate().fadeIn(delay: 100.ms).scale(begin: const Offset(0.9, 0.9)),
        _buildStatCard('Clients', '${stats.uniqueClients}', LucideIcons.users, _Accent.blue, '+5', false)
            .animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.9, 0.9)),
        _buildStatCard('Appointments', '${stats.todayCount}', LucideIcons.calendar, _Accent.amber, '-2', false)
            .animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.9, 0.9)),
        _buildStatCard('Pending', '${stats.pendingRequests}', LucideIcons.loader, _Accent.rose, '', false)
            .animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.9, 0.9)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, String trend, bool showProgress) {
    return Container(
      padding: const EdgeInsets.all(14), // ← was 16
      decoration: BoxDecoration(
        color: ShadcnTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
        boxShadow: ShadcnTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              Text(
                trend,
                style: GoogleFonts.inter(
                  color: trend.startsWith('+') ? _Accent.emerald : _Accent.rose,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.inter(color: ShadcnTheme.foreground, fontSize: 17, fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground, fontSize: 11, fontWeight: FontWeight.w600),
          ),
          if (showProgress) ...[
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: 0.7,
                minHeight: 3,
                backgroundColor: color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBookingsList(List<AppointmentModel> bookings) {
    if (bookings.isEmpty) {
      return Container(
        height: 80, // ← was 100
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ShadcnTheme.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
        ),
        child: Text(
          'No appointments for today',
          style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground, fontSize: 13, fontWeight: FontWeight.w500),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bookings.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8), // ← was 10
      itemBuilder: (context, i) {
        final b = bookings[i];
        final colors = [_Accent.blue, _Accent.indigo, _Accent.amber, _Accent.rose];
        final color = colors[i % colors.length];
        return _buildBookingCard(b, color, i)
            .animate().fadeIn(delay: (i * 100).ms, duration: 400.ms).slideX(begin: 0.1, end: 0);
      },
    );
  }

  Widget _buildBookingCard(dynamic booking, Color accent, int index) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push('/barber/booking/${booking.id}');
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE8E8E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Colored left bar
            Container(
              width: 4,
              height: 64, // ← was 72
              decoration: BoxDecoration(
                color: accent,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(13),
                  bottomLeft: Radius.circular(13),
                ),
              ),
            ),
            // Time block
            Container(
              width: 60, // ← was 64
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.calendar, size: 14, color: accent),
                  const SizedBox(height: 3),
                  Text(
                    DateFormat('HH:mm').format(booking.startTime),
                    style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 14, color: accent),
                  ),
                  Text(
                    'today',
                    style: GoogleFonts.inter(
                      color: ShadcnTheme.mutedForeground,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            // Divider
            Container(width: 1, height: 36, color: const Color(0xFFEEEEEE)),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    booking.serviceName,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13, color: ShadcnTheme.foreground),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(LucideIcons.user, size: 10, color: ShadcnTheme.mutedForeground.withOpacity(0.6)),
                      const SizedBox(width: 3),
                      Text(
                        'Client',
                        style: GoogleFonts.inter(
                          color: ShadcnTheme.mutedForeground,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Status + action
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: _Accent.amber.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Pending',
                    style: GoogleFonts.inter(color: _Accent.amber, fontSize: 9, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  icon: Icon(LucideIcons.checkCircle, color: _Accent.emerald, size: 18),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    _markComplete(booking.id);
                  },
                  tooltip: 'Mark as complete',
                  padding: const EdgeInsets.all(6),
                ),
              ],
            ),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  Widget _buildTopServicesCard(DashboardStatsModel stats) {
    final services = stats.topServices;

    return Container(
      decoration: BoxDecoration(
        color: ShadcnTheme.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
        boxShadow: ShadcnTheme.shadowSm,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F9FB),
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                Text('RANK', style: GoogleFonts.inter(color: _Accent.slate, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                const SizedBox(width: 22),
                Text('SERVICE', style: GoogleFonts.inter(color: _Accent.slate, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                const Spacer(),
                Text('APPS', style: GoogleFonts.inter(color: _Accent.slate, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
              ],
            ),
          ),
          ...services.asMap().entries.map((entry) {
            final i = entry.key;
            final s = entry.value;
            return Container(
              padding: const EdgeInsets.all(14), // ← was 16
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: ShadcnTheme.border.withOpacity(0.4))),
              ),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == 0 ? _Accent.amber.withOpacity(0.1) : ShadcnTheme.fieldFill,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: GoogleFonts.inter(
                        color: i == 0 ? _Accent.amber : _Accent.slate,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13, color: ShadcnTheme.foreground),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (s.count / 50).clamp(0.1, 1.0),
                            minHeight: 3,
                            backgroundColor: ShadcnTheme.fieldFill,
                            valueColor: AlwaysStoppedAnimation<Color>(_Accent.blue.withOpacity(0.5)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: _Accent.blue.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      '${s.count}',
                      style: GoogleFonts.inter(color: _Accent.blue, fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: (i * 100 + 400).ms).slideY(begin: 0.1, end: 0);
          }),
        ],
      ),
    );
  }
}

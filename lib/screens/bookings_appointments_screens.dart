import 'package:flutter/material.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../features/appointments/appointment_provider.dart';

// ═══════════════════════════════════════════════════
// Shared status helper
// ═══════════════════════════════════════════════════
String _statusLabel(String status) {
  switch (status.toLowerCase()) {
    case 'confirmed': return 'Confirmed';
    case 'completed': return 'Completed';
    case 'cancelled': return 'Cancelled';
    default: return 'Upcoming';
  }
}

// ═══════════════════════════════════════════════════
// MyBookingsScreen (for clients)
// ═══════════════════════════════════════════════════
class MyBookingsScreen extends ConsumerStatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  ConsumerState<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends ConsumerState<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() => ref.read(appointmentProvider.notifier).fetchClientAppointments());
  }

  @override
  void dispose() { _tabController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appointmentProvider);

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      appBar: _AppBar(
        title: 'My Bookings',
        subtitle: '${(state.upcoming.length + state.past.length)} total',
        bottom: _TabBar(controller: _tabController, tabs: const ['Upcoming', 'History']),
      ),
      body: state.isLoading && state.upcoming.isEmpty
          ? Center(child: CircularProgressIndicator(color: ShadcnTheme.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                _BookingList(items: state.upcoming, isUpcoming: true, onCancel: (id) => ref.read(appointmentProvider.notifier).cancelAppointment(id)),
                _BookingList(items: state.past, isUpcoming: false),
              ],
            ),
    );
  }
}

// ═══════════════════════════════════════════════════
// AppointmentsScreen (general / barber view)
// ═══════════════════════════════════════════════════
class AppointmentsScreen extends ConsumerStatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  ConsumerState<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends ConsumerState<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() => ref.read(appointmentProvider.notifier).fetchAppointments());
  }

  @override
  void dispose() { _tabController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appointmentProvider);

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      appBar: _AppBar(
        title: 'Appointments',
        subtitle: '${state.upcoming.length} upcoming',
        bottom: _TabBar(controller: _tabController, tabs: const ['Upcoming', 'Past']),
 Sands of Time
      ),
      body: state.isLoading && state.upcoming.isEmpty
          ? Center(child: CircularProgressIndicator(color: ShadcnTheme.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                _BookingList(items: state.upcoming, isUpcoming: true, onCancel: (id) => ref.read(appointmentProvider.notifier).cancelAppointment(id)),
                _BookingList(items: state.past, isUpcoming: false),
              ],
            ),
    );
  }
}

// ═══════════════════════════════════════════════════
// Shared list widget
// ═══════════════════════════════════════════════════
class _BookingList extends StatelessWidget {
  final List<dynamic> items;
  final bool isUpcoming;
  final void Function(String id)? onCancel;
  const _BookingList({required this.items, required this.isUpcoming, this.onCancel});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 72, height: 72, decoration: BoxDecoration(color: ShadcnTheme.mutedForeground.withOpacity(0.05), shape: BoxShape.circle),
          child: Icon(isUpcoming ? LucideIcons.calendarClock : LucideIcons.calendarCheck, size: 30, color: ShadcnTheme.mutedForeground.withOpacity(0.3))),
        const SizedBox(height: 14),
        Text(isUpcoming ? 'No upcoming appointments' : 'No history', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: ShadcnTheme.foreground)),
        const SizedBox(height: 6),
        Text('Book your next visit!', style: GoogleFonts.inter(fontSize: 12, color: ShadcnTheme.mutedForeground, fontWeight: FontWeight.w500)),
 Sands of Time
      ]));
    }

    return RefreshIndicator(
      color: ShadcnTheme.primary,
      onRefresh: () async {},
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final statusColor = item.status?.toLowerCase() == 'confirmed' ? ShadcnTheme.primary : (item.status?.toLowerCase() == 'completed' ? Colors.blue : ShadcnTheme.destructive);
          final statusLabel = _statusLabel(item.status ?? (isUpcoming ? 'confirmed' : 'completed'));

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: ShadcnTheme.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
              boxShadow: ShadcnTheme.shadowSm,
            ),
            child: Column(children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Row(children: [
                  Container(width: 42, height: 42, decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.store_rounded, size: 20, color: statusColor)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.shopName, style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 14, color: ShadcnTheme.foreground)),
                    Text('${item.serviceName} • ${item.barberName}', style: GoogleFonts.inter(fontSize: 12, color: ShadcnTheme.mutedForeground, fontWeight: FontWeight.w500)),
                  ])),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('${item.price.toInt()} DZD', style: GoogleFonts.inter(fontWeight: FontWeight.w900, fontSize: 14, color: ShadcnTheme.foreground)),
                    const SizedBox(height: 4),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                      child: Text(statusLabel, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: statusColor))),
                  ]),
                ]),
              ),
              // Divider
              Container(height: 1, color: ShadcnTheme.border.withOpacity(0.3)),
              // Footer
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Row(children: [
                  const Icon(Icons.calendar_today_rounded, size: 13, color: ShadcnTheme.mutedForeground),
                  const SizedBox(width: 6),
                  Text(DateFormat('d MMM y').format(item.startTime), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: ShadcnTheme.foreground)),
                  const SizedBox(width: 12),
                  const Icon(Icons.access_time_rounded, size: 13, color: ShadcnTheme.mutedForeground),
                  const SizedBox(width: 5),
                  Text(DateFormat('HH:mm').format(item.startTime), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: ShadcnTheme.foreground)),
                  const Spacer(),
                  if (isUpcoming && onCancel != null)
                    GestureDetector(
                      onTap: () => onCancel!(item.id),
                      child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), decoration: BoxDecoration(color: ShadcnTheme.destructive.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: ShadcnTheme.destructive.withOpacity(0.3))),
                        child: Text('Cancel', style: GoogleFonts.inter(color: ShadcnTheme.destructive, fontWeight: FontWeight.w800, fontSize: 12))),
                    ),
                ]),
              ),
            ]),
          );
        },
      ),
    );
  }
}

// ─── Shared sub-widgets ───
class _AppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final PreferredSizeWidget? bottom;
  const _AppBar({required this.title, required this.subtitle, this.bottom});

  @override
  Size get preferredSize => Size.fromHeight(bottom != null ? 100 : 64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: ShadcnTheme.card,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleSpacing: 20,
      title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w800, color: ShadcnTheme.foreground)),
        Text(subtitle, style: GoogleFonts.inter(fontSize: 11, color: ShadcnTheme.mutedForeground, fontWeight: FontWeight.w600)),
      ]),
      bottom: bottom,
      shape: Border(bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.5))),
    );
  }
}

class _TabBar extends StatelessWidget implements PreferredSizeWidget {
  final TabController controller;
  final List<String> tabs;
  const _TabBar({required this.controller, required this.tabs});

  @override
  Size get preferredSize => const Size.fromHeight(42);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ShadcnTheme.card,
      child: TabBar(
        controller: controller,
        labelColor: ShadcnTheme.primary,
        unselectedLabelColor: ShadcnTheme.mutedForeground,
        indicatorColor: ShadcnTheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        indicatorWeight: 2.5,
        labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 14),
        unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
        tabs: tabs.map((t) => Tab(text: t)).toList(),
      ),
    );
  }
}


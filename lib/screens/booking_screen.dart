import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import 'package:intl/intl.dart';
import '../core/services/availability_service.dart' show AvailabilityService, TimeSlot;
import '../core/services/appointment_service.dart';
import '../core/services/payment_service.dart';

class BookingScreen extends StatefulWidget {
  final Map<String, dynamic> args;
  const BookingScreen({super.key, required this.args});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  List<TimeSlot> _timeSlots = [];
  late List<DateTime> _dates;
  DateTime? _selectedDate;
  String? _selectedTime;
  bool _isLoadingSlots = false;
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _dates = List.generate(7, (i) => DateTime.now().add(Duration(days: i)));
    // Select first date by default
    _selectedDate = _dates[0];
    _fetchSlots();
  }

  Future<void> _fetchSlots() async {
    if (_selectedDate == null) return;
    setState(() {
      _isLoadingSlots = true;
      _timeSlots = [];
      _selectedTime = null;
    });

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final response = await AvailabilityService().getSlots(
      widget.args['shopId'], 
      dateStr, 
      widget.args['serviceId']
    );

    if (mounted) {
      setState(() {
        _isLoadingSlots = false;
        if (response.success && response.data is List) {
          _timeSlots = List<TimeSlot>.from(response.data as List);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.message ?? 'Error fetching slots')),
          );
        }
      });
    }
  }

  Future<void> _handleConfirm() async {
    if (_selectedDate == null || _selectedTime == null) return;
    HapticFeedback.mediumImpact();
    setState(() => _isConfirming = true);
    
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final price = (widget.args['price'] as num).toDouble();

    // 1. Reserve Slot (Temporary Lock)
    final reserveRes = await AppointmentService().reserve(
      widget.args['shopId'],
      widget.args['serviceId'],
      dateStr,
      _selectedTime!,
    );

    if (!reserveRes.success) {
      if (mounted) {
        setState(() => _isConfirming = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(reserveRes.message ?? 'This slot is already booked.')),
        );
      }
      return;
    }

    final reserveData = reserveRes.data;
    final String? lockId = (reserveData is Map) ? reserveData['lockId'] as String? : null;
    if (lockId == null) {
      if (mounted) {
        setState(() => _isConfirming = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid server response. Please try again.')),
        );
      }
      return;
    }

    // 2. Process Stripe Payment
    final paymentSuccess = await PaymentService().processPayment(price);
    
    if (!paymentSuccess) {
      if (mounted) {
        setState(() => _isConfirming = false);
        // Note: The lock will expire automatically on backend if not used
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment failed or was cancelled.')),
        );
      }
      return;
    }

    // 3. Finalize Booking on Backend
    final response = await AppointmentService().book(
      widget.args['shopId'],
      widget.args['serviceId'],
      dateStr,
      _selectedTime!,
      lockId: lockId,
    );

    if (mounted) {
      setState(() => _isConfirming = false);
      if (response.success) {
        final data = response.data;
        final appointmentId = (data is Map) ? data['appointmentId'] : null;
        if (appointmentId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Booking created but ID is missing.')),
          );
          return;
        }
        context.go('/booking-success/$appointmentId');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message ?? 'Booking failed')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      appBar: AppBar(
        backgroundColor: ShadcnTheme.primary,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(LucideIcons.chevronLeft, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Choose a slot',
          style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), // ← was 24/20
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Card (optional if passed via args, mostly UI placeholder now)
                  Container(
                    padding: const EdgeInsets.all(16), // ← was 20
                    margin: const EdgeInsets.only(bottom: 20), // ← was 32
                    decoration: BoxDecoration(
                      color: ShadcnTheme.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
                      boxShadow: ShadcnTheme.shadowSm,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: ShadcnTheme.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(LucideIcons.scissors, size: 22, color: ShadcnTheme.accent),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Service Selected',
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: ShadcnTheme.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.args['serviceName'] ?? 'Service',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: ShadcnTheme.mutedForeground,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${widget.args['price']} DZD',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: ShadcnTheme.accent,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Date
                  _SectionTitle('Appointment date'),
                  const SizedBox(height: 10), // ← was 16
                  SizedBox(
                    height: 82, // ← was 90
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _dates.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final date = _dates[index];
                        final isSelected = _selectedDate != null &&
                            DateUtils.isSameDay(date, _selectedDate);
                        final isToday = DateUtils.isSameDay(date, DateTime.now());

                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _selectedDate = date;
                            });
                            _fetchSlots();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            width: 62, // ← was 68
                            decoration: BoxDecoration(
                              color: isSelected ? ShadcnTheme.primary : ShadcnTheme.card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? ShadcnTheme.primary
                                    : ShadcnTheme.border.withOpacity(0.5),
                                width: isSelected ? 1.5 : 1,
                              ),
                              boxShadow: isSelected ? ShadcnTheme.shadowSm : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('EEE', 'en_US').format(date).toUpperCase(),
                                  style: GoogleFonts.inter(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: isSelected
                                        ? ShadcnTheme.primaryForeground.withOpacity(0.6)
                                        : ShadcnTheme.mutedForeground,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${date.day}',
                                  style: GoogleFonts.inter(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: isSelected
                                        ? ShadcnTheme.primaryForeground
                                        : ShadcnTheme.foreground,
                                  ),
                                ),
                                if (isToday && !isSelected)
                                  Container(
                                    margin: const EdgeInsets.only(top: 3),
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: ShadcnTheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24), // ← was 36
                  _SectionTitle('Available times'),
                  const SizedBox(height: 10), // ← was 16

                  _isLoadingSlots 
                  ? const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: Color(0xFFFFA12E))))
                  : _timeSlots.isEmpty
                    ? Center(child: Text("No slots available", style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground)))
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10, // ← was 12
                          mainAxisSpacing: 10,
                          childAspectRatio: 2.4, // ← was 2.2, slightly taller
                        ),
                        itemCount: _timeSlots.length,
                        itemBuilder: (context, index) {
                          final slot = _timeSlots[index];
                          final time = slot.time;
                          final isTaken = slot.taken;
                          final isSelected = _selectedTime == time;

                          return GestureDetector(
                            onTap: isTaken
                                ? null
                                : () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _selectedTime = time);
                                  },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                color: isTaken
                                    ? ShadcnTheme.muted
                                    : (isSelected
                                        ? ShadcnTheme.primary
                                        : ShadcnTheme.card),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isTaken
                                      ? ShadcnTheme.border.withOpacity(0.4)
                                      : (isSelected
                                          ? ShadcnTheme.primary
                                          : ShadcnTheme.border),
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  time,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    decoration: isTaken
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    color: isTaken
                                        ? ShadcnTheme.mutedForeground
                                        : (isSelected
                                            ? ShadcnTheme.primaryForeground
                                            : ShadcnTheme.foreground),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                  const SizedBox(height: 16), // ← was 24
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LegendDot(color: ShadcnTheme.primary, label: 'Selected'),
                      const SizedBox(width: 18),
                      _LegendDot(color: ShadcnTheme.card, label: 'Available', bordered: true),
                      const SizedBox(width: 18),
                      _LegendDot(color: ShadcnTheme.muted, label: 'Taken'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          if (_selectedDate != null && _selectedTime != null)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), // ← was (24,20,24,32)
              decoration: BoxDecoration(
                color: ShadcnTheme.card,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: ShadcnTheme.shadowMd,
                border: Border.all(color: ShadcnTheme.border.withOpacity(0.4)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F7F4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(LucideIcons.calendar, size: 15, color: ShadcnTheme.accent),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('EEEE d MMMM', 'en_US').format(_selectedDate!),
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: ShadcnTheme.primary,
                              ),
                            ),
                            Text(
                              'Session at $_selectedTime',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: ShadcnTheme.mutedForeground,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          '${widget.args['price']} DZD',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                            color: ShadcnTheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16), // ← was 24
                    SizedBox(
                      width: double.infinity,
                      height: 52, // ← was 56
                      child: ElevatedButton(
                        onPressed: _isConfirming ? null : _handleConfirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ShadcnTheme.primary,
                          foregroundColor: ShadcnTheme.primaryForeground,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: _isConfirming
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    ShadcnTheme.primaryForeground,
                                  ),
                                ),
                              )
                            : Text(
                                'CONFIRM APPOINTMENT',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: const Color(0xFF94A3B8),
        ),
      );
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool bordered;
  const _LegendDot({required this.color, required this.label, this.bordered = false});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: bordered ? Border.all(color: const Color(0xFFE8E8E8)) : null,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: ShadcnTheme.mutedForeground,
            ),
          ),
        ],
      );
}

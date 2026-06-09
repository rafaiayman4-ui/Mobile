import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/services/schedule_service.dart';
import '../core/models/operating_hours_model.dart';

class MyScheduleScreen extends StatefulWidget {
  const MyScheduleScreen({super.key});

  @override
  State<MyScheduleScreen> createState() => _MyScheduleScreenState();
}

class _MyScheduleScreenState extends State<MyScheduleScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  final List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  final Map<String, bool> _enabledDays = {
    'Saturday': true, 'Sunday': true, 'Monday': true,
    'Tuesday': true, 'Wednesday': true, 'Thursday': true, 'Friday': false,
  };
  final Map<String, String> _openTimes = {
    'Saturday': '09:00', 'Sunday': '09:00', 'Monday': '09:00',
    'Tuesday': '09:00', 'Wednesday': '09:00', 'Thursday': '09:00', 'Friday': '09:00',
  };
  final Map<String, String> _closeTimes = {
    'Saturday': '19:00', 'Sunday': '19:00', 'Monday': '19:00',
    'Tuesday': '19:00', 'Wednesday': '19:00', 'Thursday': '19:00', 'Friday': '19:00',
  };

  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _fetchSchedule();
  }

  Future<void> _fetchSchedule() async {
    setState(() => _isLoading = true);
    final res = await ScheduleService().getHours();
    if (mounted) {
      if (res.success && res.data != null) {
        final hours = (res.data as List).cast<OperatingHoursModel>();
        setState(() {
          for (var h in hours) {
            String dayEn = _mapDayNumToEn(h.dayOfWeek);
            _enabledDays[dayEn] = !h.isClosed;
            if (h.openTime != null) _openTimes[dayEn] = h.openTime!.substring(0, 5);
            if (h.closeTime != null) _closeTimes[dayEn] = h.closeTime!.substring(0, 5);
          }
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  String _mapDayNumToEn(int d) {
    const p = {1: 'Monday', 2: 'Tuesday', 3: 'Wednesday', 4: 'Thursday', 5: 'Friday', 6: 'Saturday', 7: 'Sunday'};
    return p[d] ?? 'Monday';
  }
  
  int _mapEnToNum(String f) {
    const p = {'Monday': 1, 'Tuesday': 2, 'Wednesday': 3, 'Thursday': 4, 'Friday': 5, 'Saturday': 6, 'Sunday': 7};
    return p[f] ?? 1;
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    final payload = _days.map((d) {
      return {
        'dayOfWeek': _mapEnToNum(d),
        'openTime': _openTimes[d] == null ? null : '${_openTimes[d]}:00',
        'closeTime': _closeTimes[d] == null ? null : '${_closeTimes[d]}:00',
        'isClosed': !(_enabledDays[d] ?? false),
      };
    }).toList();

    final res = await ScheduleService().updateHours(payload);
    if (mounted) {
      setState(() {
        _isSaving = false;
        if (res.success) _hasChanges = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? (res.success ? 'Saved' : 'Error'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabledCount = _enabledDays.values.where((v) => v).length;

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      appBar: AppBar(
        backgroundColor: ShadcnTheme.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 24,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Opening Hours',
              style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w700, color: ShadcnTheme.foreground),
            ),
            Text(
              '$enabledCount days of activity per week',
              style: GoogleFonts.inter(fontSize: 11, color: ShadcnTheme.mutedForeground, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        shape: Border(bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.4))),
        actions: [
          if (_hasChanges)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: IntrinsicWidth(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : () {
                      HapticFeedback.mediumImpact();
                      _handleSave();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ShadcnTheme.primary,
                      foregroundColor: ShadcnTheme.primaryForeground,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      minimumSize: const Size(0, 34),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                    ),
                    child: Text(
                      'SAVE',
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.4),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFA12E), strokeWidth: 3))
          : SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40), // ← was (24,20,24,40)
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Banner
            Container(
              padding: const EdgeInsets.all(16), // ← was 20
              decoration: BoxDecoration(
                color: ShadcnTheme.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
                boxShadow: ShadcnTheme.shadowSm,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: ShadcnTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(LucideIcons.calendar, color: ShadcnTheme.primary, size: 18),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Schedule Management',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: ShadcnTheme.foreground,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Configure your slots to allow online booking.',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: ShadcnTheme.mutedForeground,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20), // ← was 32

            Text(
              'WEEKLY SCHEDULE',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
                color: ShadcnTheme.mutedForeground,
              ),
            ),
            const SizedBox(height: 10), // ← was 16

            // Day Rows Card
            Container(
              decoration: BoxDecoration(
                color: ShadcnTheme.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
                boxShadow: ShadcnTheme.shadowSm,
              ),
              child: Column(
                children: _days.asMap().entries.map((entry) {
                  final i = entry.key;
                  final day = entry.value;
                  final isEnabled = _enabledDays[day] ?? false;
                  final isLast = i == _days.length - 1;

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // ← was (20,18)
                        child: Row(
                          children: [
                            SizedBox(
                              width: 76, // ← was 80
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    day,
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                      color: isEnabled
                                          ? ShadcnTheme.foreground
                                          : ShadcnTheme.mutedForeground.withOpacity(0.4),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isEnabled ? 'Open' : 'Closed',
                                    style: GoogleFonts.inter(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: isEnabled
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFFCBD5E1),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: isEnabled
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _TimeChip(
                                          time: _openTimes[day] ?? '09:00',
                                          onTap: () async {
                                            final t = await _pickTime(context, _openTimes[day] ?? '09:00');
                                            if (t != null) {
                                              setState(() { _openTimes[day] = t; _hasChanges = true; });
                                            }
                                          },
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                          child: Text(
                                            '—',
                                            style: TextStyle(
                                              color: ShadcnTheme.border,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                        _TimeChip(
                                          time: _closeTimes[day] ?? '19:00',
                                          onTap: () async {
                                            final t = await _pickTime(context, _closeTimes[day] ?? '19:00');
                                            if (t != null) {
                                              setState(() { _closeTimes[day] = t; _hasChanges = true; });
                                            }
                                          },
                                        ),
                                      ],
                                    )
                                  : const SizedBox(),
                            ),
                            const SizedBox(width: 6),
                            Transform.scale(
                              scale: 0.8,
                              child: Switch(
                                value: isEnabled,
                                activeColor: ShadcnTheme.primary,
                                activeTrackColor: ShadcnTheme.primary.withOpacity(0.2),
                                inactiveThumbColor: Colors.white,
                                inactiveTrackColor: ShadcnTheme.fieldFill,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                onChanged: (val) {
                                  HapticFeedback.selectionClick();
                                  setState(() { _enabledDays[day] = val; _hasChanges = true; });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isLast)
                        Divider(height: 1, indent: 16, endIndent: 16, color: ShadcnTheme.border.withOpacity(0.3)),
                    ],
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20), // ← was 32

            // Holiday Card
            Container(
              padding: const EdgeInsets.all(16), // ← was 20
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7).withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFEF3C7)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: ShadcnTheme.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(LucideIcons.palmtree, color: ShadcnTheme.primary, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Exceptional absence',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: ShadcnTheme.foreground,
                              ),
                            ),
                            Text(
                              'Notify at least 48h in advance.',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: ShadcnTheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14), // ← was 20
                  SizedBox(
                    width: double.infinity,
                    height: 46, // ← was 50
                    child: OutlinedButton(
                      onPressed: () => HapticFeedback.lightImpact(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ShadcnTheme.foreground,
                        side: BorderSide(color: ShadcnTheme.border, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        backgroundColor: ShadcnTheme.card,
                      ),
                      child: Text(
                        'REQUEST LEAVE',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _pickTime(BuildContext context, String current) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: ShadcnTheme.primary,
              onPrimary: ShadcnTheme.primaryForeground,
              onSurface: ShadcnTheme.foreground,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return null;
    return '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
  }
}

class _TimeChip extends StatelessWidget {
  final String time;
  final VoidCallback onTap;
  const _TimeChip({required this.time, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: ShadcnTheme.fieldFill,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: ShadcnTheme.border),
        ),
        child: Text(
          time,
          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: ShadcnTheme.foreground),
        ),
      ),
    );
  }
}

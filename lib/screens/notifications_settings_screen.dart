import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';
import '../core/services/user_service.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _pushNotifications = true;
  bool _appointmentReminders = true;
  bool _marketingEmails = false;
  bool _smsAlerts = true;

  void _saveSettings() {
    UserService().updateSettings({
      'pushNotifications': _pushNotifications,
      'appointmentReminders': _appointmentReminders,
      'smsAlerts': _smsAlerts,
      'marketingEmails': _marketingEmails,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      appBar: AppBar(
        backgroundColor: ShadcnTheme.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(LucideIcons.chevronLeft, color: ShadcnTheme.foreground),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Notifications',
          style: GoogleFonts.inter(
            color: ShadcnTheme.foreground,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
        shape: Border(bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.5))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('GENERAL PREFERENCES'),
          const SizedBox(height: 12),
          _buildSettingsCard([
            _buildSwitchTile(
              title: 'Push Notifications',
              subtitle: 'Receive alerts on this device',
              value: _pushNotifications,
              onChanged: (v) => setState(() {
                _pushNotifications = v;
                _saveSettings();
              }),
              icon: LucideIcons.bellRing,
              iconColor: const Color(0xFF3B82F6),
            ),
            _buildSwitchTile(
              title: 'Appointment reminders',
              subtitle: 'Alerts 1h before your session',
              value: _appointmentReminders,
              onChanged: (v) => setState(() {
                _appointmentReminders = v;
                _saveSettings();
              }),
              icon: LucideIcons.calendarClock,
              iconColor: const Color(0xFF10B981),
            ),
          ]),
          const SizedBox(height: 28),
          _buildSectionHeader('COMMUNICATION CHANNELS'),
          const SizedBox(height: 12),
          _buildSettingsCard([
            _buildSwitchTile(
              title: 'SMS Alerts',
              subtitle: 'Text message notifications',
              value: _smsAlerts,
              onChanged: (v) => setState(() {
                _smsAlerts = v;
                _saveSettings();
              }),
              icon: LucideIcons.messageSquare,
              iconColor: const Color(0xFFFFA12E),
            ),
            _buildSwitchTile(
              title: 'Marketing emails',
              subtitle: 'Offers and news from SalonTime',
              value: _marketingEmails,
              onChanged: (v) => setState(() {
                _marketingEmails = v;
                _saveSettings();
              }),
              icon: LucideIcons.mail,
              iconColor: const Color(0xFF8B5CF6),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: ShadcnTheme.mutedForeground,
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: ShadcnTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
        boxShadow: ShadcnTheme.shadowSm,
      ),
      child: Column(
        children: children.asMap().entries.map((entry) {
          final idx = entry.key;
          final widget = entry.value;
          final isLast = idx == children.length - 1;
          return Column(
            children: [
              widget,
              if (!isLast) const Divider(height: 1, indent: 56, color: Color(0xFFF6F6F6)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
    required Color iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ShadcnTheme.foreground,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: ShadcnTheme.mutedForeground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: ShadcnTheme.primary,
          ),
        ],
      ),
    );
  }
}


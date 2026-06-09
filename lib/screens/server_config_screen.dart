import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons/lucide_icons.dart';
import '../core/config/app_config.dart';
import '../core/theme.dart';

class ServerConfigScreen extends StatefulWidget {
  const ServerConfigScreen({super.key});

  @override
  State<ServerConfigScreen> createState() => _ServerConfigScreenState();
}

class _ServerConfigScreenState extends State<ServerConfigScreen> {
  final _ipController = TextEditingController();
  final _portController = TextEditingController(text: '3000');
  bool _validating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ipController.text = _extractIp(AppConfig.baseUrl) ?? '192.168.1.2';
    _portController.text = _extractPort(AppConfig.baseUrl) ?? '3000';
  }

  String? _extractIp(String url) {
    final m = RegExp(r'https?://([^:/]+)').firstMatch(url);
    return m?.group(1);
  }

  String? _extractPort(String url) {
    final m = RegExp(r'https?://[^:/]+:(\d+)').firstMatch(url);
    return m?.group(1);
  }

  String _buildUrl() {
    final ip = _ipController.text.trim();
    final port = _portController.text.trim();
    return 'http://$ip:$port/api';
  }

  Future<void> _validateAndSave() async {
    final ip = _ipController.text.trim();
    final port = _portController.text.trim();
    if (ip.isEmpty || port.isEmpty) {
      setState(() => _error = 'IP and port required');
      return;
    }
    setState(() {
      _validating = true;
      _error = null;
    });

    final base = _buildUrl();
    final healthUrl = base.replaceAll(RegExp(r'/api/?$'), '') + '/health';

    try {
      final res = await http
          .get(Uri.parse(healthUrl))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }
      await AppConfig.setBaseUrl(base);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Server reached. Configuration saved.')),
      );
      context.go('/splash');
    } on SocketException {
      _fail('Unable to reach the server.');
    } on TimeoutException {
      _fail('Timeout. Check the IP.');
    } catch (e) {
      _fail('Validation failed: $e');
    }
  }

  void _fail(String msg) {
    if (!mounted) return;
    setState(() {
      _validating = false;
      _error = msg;
    });
  }

  Future<void> _skip() async {
    await AppConfig.setBaseUrl(_buildUrl());
    if (!mounted) return;
    context.go('/splash');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: ShadcnTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(LucideIcons.server, size: 26, color: ShadcnTheme.primary),
              ),
              const SizedBox(height: 18),
              Text(
                'Server Configuration',
                style: GoogleFonts.inter(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: ShadcnTheme.foreground,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Enter the local IP address of your backend PC.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: ShadcnTheme.mutedForeground,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              _label('IP Address'),
              _input(_ipController, hint: '192.168.1.2', keyboardType: TextInputType.url),
              const SizedBox(height: 14),
              _label('Port'),
              _input(_portController, hint: '3000', keyboardType: TextInputType.number),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ShadcnTheme.destructive.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.alertCircle, color: ShadcnTheme.destructive, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: ShadcnTheme.destructive,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _validating ? null : _validateAndSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ShadcnTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: _validating
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          'TEST AND SAVE',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.5),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _validating ? null : _skip,
                child: Text(
                  'Save without testing',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: ShadcnTheme.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Tip: find your IP with `ipconfig` (Windows) or `ifconfig` (Mac/Linux). Phone and PC must be on the same WiFi.',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: ShadcnTheme.mutedForeground,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          t,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: ShadcnTheme.foreground,
          ),
        ),
      );

  Widget _input(TextEditingController c, {String? hint, TextInputType? keyboardType}) {
    return Container(
      decoration: BoxDecoration(
        color: ShadcnTheme.fieldFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ShadcnTheme.border),
      ),
      child: TextField(
        controller: c,
        keyboardType: keyboardType,
        inputFormatters: keyboardType == TextInputType.number
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
        cursorColor: ShadcnTheme.primary,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}

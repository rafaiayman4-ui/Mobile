import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme.dart';
import '../core/services/service_service.dart';
import '../core/models/service_model.dart';
import '../widgets/custom_text_field.dart';

class MyServicesScreen extends StatefulWidget {
  const MyServicesScreen({super.key});

  @override
  State<MyServicesScreen> createState() => _MyServicesScreenState();
}

class _MyServicesScreenState extends State<MyServicesScreen> {
  bool _isLoading = true;
  List<ServiceModel> _services = [];

  @override
  void initState() {
    super.initState();
    _fetchServices();
  }

  Future<void> _fetchServices() async {
    setState(() => _isLoading = true);
    final res = await ServiceService().getMyServices();
    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _services = (res.data as List).cast<ServiceModel>();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteService(String id) async {
    final res = await ServiceService().deleteService(id);
    if (res.success) {
      setState(() => _services.removeWhere((s) => s.id == id));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Error')));
    }
  }

  @override
  Widget build(BuildContext context) {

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
              'My Services',
              style: GoogleFonts.inter(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: ShadcnTheme.foreground,
              ),
            ),
            Text(
              '${_services.length} services configured',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: ShadcnTheme.mutedForeground,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        shape: Border(bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.4))),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFA12E), strokeWidth: 3))
          : _services.isEmpty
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
                    child: Icon(LucideIcons.scissors, size: 28, color: ShadcnTheme.border),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No services yet',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ShadcnTheme.foreground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Add your first services\nto be visible to clients.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: ShadcnTheme.mutedForeground,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
              itemCount: _services.length,
              itemBuilder: (context, index) {
                final service = _services[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10), // ← was 12
                  padding: const EdgeInsets.all(16), // ← was 18
                  decoration: BoxDecoration(
                    color: ShadcnTheme.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
                    boxShadow: ShadcnTheme.shadowSm,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: ShadcnTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.content_cut_rounded,
                          size: 20,
                          color: ShadcnTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.name,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: ShadcnTheme.foreground,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                _Pill(LucideIcons.clock, '${service.durationMinutes} min',
                                    const Color(0xFF2563EB)),
                                const SizedBox(width: 6),
                                _Pill(LucideIcons.banknote, '${service.price.toInt()} DZD',
                                    const Color(0xFF10B981)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        children: [
                          _ActionBtn(
                            icon: LucideIcons.pencil,
                            color: ShadcnTheme.mutedForeground,
                            onTap: () => _showEditDialog(context, service),
                          ),
                          const SizedBox(height: 7),
                          _ActionBtn(
                            icon: LucideIcons.trash2,
                            color: const Color(0xFFEF4444),
                            onTap: () {
                              HapticFeedback.lightImpact();
                              _deleteService(service.id);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: (index * 80).ms, duration: 400.ms).slideX(begin: 0.1, end: 0);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        backgroundColor: ShadcnTheme.primary,
        foregroundColor: ShadcnTheme.primaryForeground,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: Icon(LucideIcons.plus, color: ShadcnTheme.primaryForeground, size: 17),
        label: Text(
          'ADD SERVICE',
          style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.4),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final durationCtrl = TextEditingController();
    _showServiceDialog(context, 'Add service', nameCtrl, priceCtrl, durationCtrl, () async {
      if (nameCtrl.text.isEmpty) return;
      final res = await ServiceService().createService({
        'name': nameCtrl.text,
        'price': double.tryParse(priceCtrl.text) ?? 0,
        'durationMinutes': int.tryParse(durationCtrl.text) ?? 30,
      });
      if (!mounted) return;
      if (res.success) {
        _fetchServices();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service added!'), backgroundColor: Colors.green));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Error while adding'), backgroundColor: Colors.red));
      }
    });
  }

  void _showEditDialog(BuildContext context, ServiceModel service) {
    final nameCtrl = TextEditingController(text: service.name);
    final priceCtrl = TextEditingController(text: '${service.price.toInt()}');
    final durationCtrl = TextEditingController(text: '${service.durationMinutes}');
    _showServiceDialog(context, 'Edit service', nameCtrl, priceCtrl, durationCtrl, () async {
      if (nameCtrl.text.isEmpty) return;
      final res = await ServiceService().updateService(service.id, {
        'name': nameCtrl.text,
        'price': double.tryParse(priceCtrl.text) ?? 0,
        'durationMinutes': int.tryParse(durationCtrl.text) ?? 30,
      });
      if (!mounted) return;
      if (res.success) {
        _fetchServices();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service updated!'), backgroundColor: Colors.green));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Error while updating'), backgroundColor: Colors.red));
      }
    });
  }

  void _showServiceDialog(
    BuildContext context,
    String title,
    TextEditingController nameCtrl,
    TextEditingController priceCtrl,
    TextEditingController durationCtrl,
    VoidCallback onConfirm,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ShadcnTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24, // ← was +32
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: ShadcnTheme.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18), // ← was 24
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: ShadcnTheme.foreground,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 16), // ← was 24
            CustomTextField(
              label: 'Service name',
              controller: nameCtrl,
              hintText: 'e.g. Haircut + Beard',
            ),
            const SizedBox(height: 10), // ← was 16
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Price (DZD)',
                    controller: priceCtrl,
                    hintText: '1500',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomTextField(
                    label: 'Duration (min)',
                    controller: durationCtrl,
                    hintText: '45',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20), // ← was 32
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  onConfirm();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ShadcnTheme.primary,
                  foregroundColor: ShadcnTheme.primaryForeground,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  'Save',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Pill(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 11, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
      );
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme.dart';
import '../core/services/team_service.dart';
import '../core/models/staff_model.dart';

class TeamManagementScreen extends StatefulWidget {
  const TeamManagementScreen({super.key});

  @override
  State<TeamManagementScreen> createState() => _TeamManagementScreenState();
}

class _TeamManagementScreenState extends State<TeamManagementScreen> {
  bool _isLoading = true;
  List<StaffModel> _team = [];

  @override
  void initState() {
    super.initState();
    _fetchTeam();
  }

  Future<void> _fetchTeam() async {
    setState(() => _isLoading = true);
    final res = await TeamService().getTeam();
    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _team = res.data as List<StaffModel>;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? "Loading error")));
      }
    }
  }

  void _showAddStaffDialog() {
    final nameController = TextEditingController();
    String selectedRole = 'BARBER';
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24, right: 24, top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Add Barber Profile', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text("Create a profile so a client can book with them.", style: GoogleFonts.inter(color: Colors.grey)),
                  const SizedBox(height: 24),
                  
                  Text('Full Name', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: 'John Doe',
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Text('Role', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedRole,
                    items: const [
                      DropdownMenuItem(value: 'BARBER', child: Text('Barber (Schedule Access)')),
                      DropdownMenuItem(value: 'MANAGER', child: Text('Manager (Admin Access)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedRole = val);
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[200]!)),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : () async {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;
                        setModalState(() => isSubmitting = true);
                        
                        final res = await TeamService().addStaff(name, selectedRole);
                        if (mounted) {
                          if (res.success) {
                            Navigator.pop(context);
                            _fetchTeam(); // Refresh
                          } else {
                            setModalState(() => isSubmitting = false);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? "Error")));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ShadcnTheme.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isSubmitting 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text('Add', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }
        );
      }
    );
  }

  void _removeStaff(String staffId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this collaborator?'),
        content: Text('Do you really want to remove $name from your shop?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              await TeamService().removeStaff(staffId);
              _fetchTeam();
            }, 
            child: const Text('Remove', style: TextStyle(color: Colors.red))
          ),
        ],
      )
    );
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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Team',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus, color: Colors.white),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showAddStaffDialog();
            },
          ),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: ShadcnTheme.primary))
        : ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Manage your collaborators and their access to the shop.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: ShadcnTheme.mutedForeground,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),

          ..._team.map((staff) {
            final initials = staff.fullName.trim().isNotEmpty 
              ? staff.fullName.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase() 
              : '??';

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildTeamMember(
                staff: staff,
                initials: initials,
              ),
            );
          }),

          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: ShadcnTheme.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ShadcnTheme.primary.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.info, color: ShadcnTheme.primary, size: 18),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    "Collaborators added here are simple profiles for booking. They don't need a SalonTime account.",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: ShadcnTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamMember({
    required StaffModel staff,
    required String initials,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              color: staff.isOwner
                  ? ShadcnTheme.primary.withOpacity(0.10)
                  : ShadcnTheme.mutedForeground.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initials,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: staff.isOwner ? ShadcnTheme.primary : ShadcnTheme.mutedForeground,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        staff.fullName,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: ShadcnTheme.foreground,
                        ),
                      ),
                    ),
                    if (staff.isOwner) ...[
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: ShadcnTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'OWNER',
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: ShadcnTheme.primary,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  staff.role,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: ShadcnTheme.mutedForeground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (!staff.isOwner && staff.staffId != null)
            GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                _removeStaff(staff.staffId!, staff.fullName);
              },
              child: const Icon(LucideIcons.trash2, size: 18, color: Colors.redAccent),
            ),
        ],
      ),
    );
  }
}

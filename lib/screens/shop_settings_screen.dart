import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/custom_button.dart';
import '../core/services/shop_service.dart';
import '../core/models/shop_model.dart';

class ShopSettingsScreen extends StatefulWidget {
  const ShopSettingsScreen({super.key});

  @override
  State<ShopSettingsScreen> createState() => _ShopSettingsScreenState();
}

class _ShopSettingsScreenState extends State<ShopSettingsScreen> {
  final _shopNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _cityController = TextEditingController();
  final _districtController = TextEditingController();
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isUploadingImages = false;
  ShopModel? _shop;
  List<ShopImage> _images = [];

  @override
  void initState() {
    super.initState();
    _fetchShop();
    _fetchImages();
  }

  Future<void> _fetchImages() async {
    final res = await ShopService().listMyShopImages();
    if (mounted && res.success && res.data is List<ShopImage>) {
      setState(() => _images = res.data as List<ShopImage>);
    }
  }

  Future<void> _pickAndUploadImages() async {
    HapticFeedback.lightImpact();
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 85, limit: 8);
    if (picked.isEmpty) return;

    setState(() => _isUploadingImages = true);
    final files = picked.map((x) => File(x.path)).toList();
    final res = await ShopService().uploadShopImages(files);

    if (!mounted) return;
    setState(() => _isUploadingImages = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(res.success ? 'Photos added' : (res.message ?? 'Upload failed')),
      backgroundColor: res.success ? Colors.green : Colors.red,
    ));
    if (res.success) _fetchImages();
  }

  Future<void> _deleteImage(ShopImage img) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete photo?'),
        content: const Text('This action is irreversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final res = await ShopService().deleteShopImage(img.id);
    if (!mounted) return;
    if (res.success) {
      setState(() => _images.removeWhere((i) => i.id == img.id));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message ?? 'Delete error')),
      );
    }
  }

  Future<void> _fetchShop() async {
    final res = await ShopService().getMyShop();
    if (mounted) {
      if (res.success && res.data != null) {
        setState(() {
          _shop = res.data as ShopModel;
          _shopNameController.text = _shop!.name;
          _bioController.text = _shop!.bio ?? '';
          _cityController.text = _shop!.city ?? '';
          _districtController.text = _shop!.district ?? '';
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleSave() async {
    setState(() => _isSaving = true);
    final res = await ShopService().updateMyShop({
      'name': _shopNameController.text,
      'bio': _bioController.text,
      'city': _cityController.text,
      'district': _districtController.text,
      'chairs': _shop?.chairs ?? 1,
      'specialties': _shop?.specialties ?? [],
    });
    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res.message ?? (res.success ? 'Saved' : 'Error')),
        backgroundColor: res.success ? Colors.green : Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: ShadcnTheme.background,
        body: const Center(child: CircularProgressIndicator(color: Color(0xFFFFA12E), strokeWidth: 3)),
      );
    }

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
          'Shop settings',
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Section label
            Text(
              'SHOP PHOTOS',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: ShadcnTheme.mutedForeground,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _images.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (ctx, i) {
                  if (i == 0) return _buildAddPhoto();
                  return _buildPhotoTile(_images[i - 1]);
                },
              ),
            ),

            const SizedBox(height: 24), // ← was 32

            _buildInputField(
              label: 'Shop name',
              controller: _shopNameController,
              icon: LucideIcons.store,
            ),
            const SizedBox(height: 12), // ← was 20
            _buildInputField(
              label: 'Description / Bio',
              controller: _bioController,
              icon: LucideIcons.info,
              maxLines: 3,
            ),
            const SizedBox(height: 12), // ← was 20
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    label: 'City',
                    controller: _cityController,
                    icon: LucideIcons.mapPin,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildInputField(
                    label: 'District',
                    controller: _districtController,
                    icon: LucideIcons.map,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24), // ← was 32

            Text(
              'OPENING HOURS',
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: ShadcnTheme.mutedForeground,
              ),
            ),
            const SizedBox(height: 10), // ← was 12
            _buildHoursCard(),

            const SizedBox(height: 32), // ← was 48
            CustomButton(
              text: _isSaving ? 'Saving...' : 'Save changes',
              onPressed: _isSaving ? () {} : () {
                HapticFeedback.mediumImpact();
                _handleSave();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ShadcnTheme.foreground,
          ),
        ),
        const SizedBox(height: 4), // ← was 8
        Container(
          decoration: BoxDecoration(
            color: ShadcnTheme.fieldFill,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ShadcnTheme.border),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: ShadcnTheme.foreground,
            ),
            cursorColor: ShadcnTheme.primary,
            cursorHeight: 18,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, size: 17, color: ShadcnTheme.primary),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13, // ← was 16 (all)
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddPhoto() {
    return GestureDetector(
      onTap: _isUploadingImages ? null : _pickAndUploadImages,
      child: Container(
        width: 92,
        height: 92,
        decoration: BoxDecoration(
          color: ShadcnTheme.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ShadcnTheme.border),
        ),
        child: Center(
          child: _isUploadingImages
              ? const SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFFFA12E)),
                )
              : Icon(LucideIcons.camera, color: ShadcnTheme.primary, size: 22),
        ),
      ),
    );
  }

  Widget _buildPhotoTile(ShopImage img) {
    final url = ShopService.resolveImageUrl(img.url);
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: CachedNetworkImage(
            imageUrl: url,
            width: 92,
            height: 92,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(
              width: 92, height: 92,
              color: ShadcnTheme.fieldFill,
              child: const Center(
                child: SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            errorWidget: (_, __, ___) => Container(
              width: 92, height: 92,
              color: ShadcnTheme.fieldFill,
              child: Icon(LucideIcons.imageOff, color: ShadcnTheme.border),
            ),
          ),
        ),
        if (img.isCover)
          Positioned(
            left: 4, top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: ShadcnTheme.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'COVER',
                style: GoogleFonts.inter(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5),
              ),
            ),
          ),
        Positioned(
          right: 2, top: 2,
          child: GestureDetector(
            onTap: () => _deleteImage(img),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.x, color: Colors.white, size: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHoursCard() {
    return Container(
      padding: const EdgeInsets.all(16), // ← was 20
      decoration: BoxDecoration(
        color: ShadcnTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
        boxShadow: ShadcnTheme.shadowSm,
      ),
      child: Column(
        children: [
          _buildHourRow('Monday – Friday', '09:00 – 20:00'),
          Divider(height: 20, color: ShadcnTheme.border.withOpacity(0.4)), // ← was height:24
          _buildHourRow('Saturday', '10:00 – 18:00'),
          Divider(height: 20, color: ShadcnTheme.border.withOpacity(0.4)),
          _buildHourRow('Sunday', 'Closed', isClosed: true),
        ],
      ),
    );
  }

  Widget _buildHourRow(String day, String hours, {bool isClosed = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          day,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: ShadcnTheme.foreground,
          ),
        ),
        Text(
          hours,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: isClosed ? ShadcnTheme.destructive : ShadcnTheme.primary,
          ),
        ),
      ],
    );
  }
}

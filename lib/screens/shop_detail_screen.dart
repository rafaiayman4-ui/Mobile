import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/services/shop_service.dart';
import '../core/services/favorite_service.dart';
import '../core/services/review_service.dart';
import '../core/models/shop_model.dart';
import '../core/models/service_model.dart';
import '../core/models/review_model.dart';

class ShopDetailScreen extends StatefulWidget {
  final String shopId;
  const ShopDetailScreen({super.key, required this.shopId});

  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen> {
  bool _isLoading = true;
  ShopModel? _shop;
  List<ServiceModel> _services = [];
  List<ReviewModel> _reviews = [];
  bool _isFavorited = false;
  ServiceModel? _selectedService;
  final PageController _galleryController = PageController();
  int _galleryIndex = 0;

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _fetchShop();
    _fetchReviews();
  }

  Future<void> _fetchReviews() async {
    final res = await ReviewService().getShopReviews(widget.shopId);
    if (mounted && res.success && res.data is List<ReviewModel>) {
      setState(() => _reviews = res.data as List<ReviewModel>);
    }
  }

  Future<void> _fetchShop() async {
    final response = await ShopService().getShopById(widget.shopId);
    if (mounted) {
      if (response.success && response.data != null) {
        final shopData = response.data as ShopModel;
        final isFav = await FavoriteService().checkFavorite(widget.shopId);
        setState(() {
          _shop = shopData;
          _services = shopData.services ?? [];
          _isFavorited = isFav;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message ?? 'Error loading shop')),
        );
      }
    }
  }

  Future<void> _toggleFavorite() async {
    setState(() => _isFavorited = !_isFavorited);
    final service = FavoriteService();
    final res = _isFavorited 
        ? await service.add(widget.shopId) 
        : await service.remove(widget.shopId);
        
    if (!res.success && mounted) {
      // Revert on failure
      setState(() => _isFavorited = !_isFavorited);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message ?? 'Error updating favorite')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: ShadcnTheme.background,
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFFFFA12E), strokeWidth: 3),
        ),
      );
    }

    final shop = _shop;

    if (shop == null) {
      return Scaffold(
        backgroundColor: ShadcnTheme.background,
        body: Center(
          child: Text(
            'Shop not found.',
            style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Cover Image App Bar
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(10),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  context.pop();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(LucideIcons.chevronLeft, size: 20, color: ShadcnTheme.primary),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      _isFavorited ? LucideIcons.heart : LucideIcons.heart, 
                      size: 17, 
                      color: _isFavorited ? Colors.red : const Color(0xFF797979),
                    ),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _toggleFavorite();
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(LucideIcons.share2, size: 17, color: const Color(0xFF797979)),
                    onPressed: () => HapticFeedback.lightImpact(),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildGallery(shop),
            ),
          ),

          // Shop Info
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: ShadcnTheme.background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              transform: Matrix4.translationValues(0, -28, 0),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0), // ← was (24,32,24,0)
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                shop.name,
                                style: GoogleFonts.inter(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.8,
                                  color: ShadcnTheme.primary,
                                ),
                              ),
                              const SizedBox(height: 4), // ← was 8
                              Row(
                                children: [
                                  Icon(LucideIcons.mapPin, size: 13, color: const Color(0xFFFFA12E)),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${shop.district ?? ""}${shop.district != null && shop.city != null ? ", " : ""}${shop.city ?? ""}',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      color: ShadcnTheme.mutedForeground,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                          decoration: BoxDecoration(
                            color: ShadcnTheme.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: ShadcnTheme.accent.withOpacity(0.2)),
                          ),
                          child: Row(
                            children: [
                              Icon(LucideIcons.star, size: 16, color: ShadcnTheme.accent),
                              const SizedBox(width: 4),
                              Text(
                                '${shop.rating}',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: ShadcnTheme.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 16), // ← was 24

                    // Highlights
                    Row(
                      children: [
                        _HighlightItem(LucideIcons.clock, '8h - 20h'),
                        const SizedBox(width: 12), // ← was 16
                        _HighlightItem(LucideIcons.scissors, '${shop.chairs} chairs'),
                        const SizedBox(width: 12),
                        _HighlightItem(LucideIcons.zap, 'Express'),
                      ],
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                    const SizedBox(height: 20), // ← was 32

                    Text(
                      'AVAILABLE SERVICES',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 12), // ← was 16
                  ],
                ),
              ),
            ),
          ),

          // Services List
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final service = _services[index];
                  final isSelected = _selectedService?.id == service.id;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10), // ← was 12
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedService = service);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.all(14), // ← was 18
                        decoration: BoxDecoration(
                          color: ShadcnTheme.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? ShadcnTheme.primary : ShadcnTheme.border.withOpacity(0.5),
                            width: isSelected ? 1.5 : 1,
                          ),
                          boxShadow: isSelected ? ShadcnTheme.shadowMd : ShadcnTheme.shadowSm,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFFFA12E)
                                    : const Color(0xFFFFA12E).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                LucideIcons.scissors,
                                size: 19,
                                color: isSelected ? Colors.white : const Color(0xFFFFA12E),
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
                                      color: ShadcnTheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${service.durationMinutes} min • Premium service',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: const Color(0xFF94A3B8),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${service.price.toInt()} DZD',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: ShadcnTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: (index * 60 + 400).ms).slideX(begin: 0.05, end: 0);
                },
                childCount: _services.length,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CUSTOMER REVIEWS',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                  Text(
                    '${_reviews.length} reviews',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: ShadcnTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: buildReviewsSection()),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),

      // Bottom CTA
      bottomSheet: _selectedService != null
          ? Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), // ← was (24,20,24,32)
              decoration: BoxDecoration(
                color: ShadcnTheme.card,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: ShadcnTheme.shadowMd,
                border: Border.all(color: ShadcnTheme.border.withOpacity(0.4)),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TOTAL PRICE',
                            style: GoogleFonts.inter(
                              fontSize: 9,
                              color: const Color(0xFF94A3B8),
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_selectedService!.price.toInt()} DZD',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: ShadcnTheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 52, // ← was 56
                        child: ElevatedButton(
                          onPressed: () {
                            HapticFeedback.mediumImpact();
                            context.push('/book', extra: {
                              'shopId': shop.id,
                              'serviceId': _selectedService!.id,
                              'serviceName': _selectedService!.name,
                              'price': _selectedService!.price,
                              'duration': _selectedService!.durationMinutes,
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ShadcnTheme.primary,
                            foregroundColor: ShadcnTheme.primaryForeground,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          child: Text(
                            'BOOK NOW',
                            style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildGallery(ShopModel shop) {
    final urls = <String>[];
    if (shop.images.isNotEmpty) {
      urls.addAll(shop.images.map(ShopService.resolveImageUrl));
    } else if (shop.imageUrl != null && shop.imageUrl!.isNotEmpty) {
      urls.add(ShopService.resolveImageUrl(shop.imageUrl!));
    }
    if (urls.isEmpty) {
      return Container(
        color: const Color(0xFFE8E8E8),
        child: Icon(LucideIcons.image, size: 48, color: const Color(0xFF94A3B8)),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _galleryController,
          itemCount: urls.length,
          onPageChanged: (i) => setState(() => _galleryIndex = i),
          itemBuilder: (_, i) => CachedNetworkImage(
            imageUrl: urls[i],
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: const Color(0xFFE8E8E8)),
            errorWidget: (_, __, ___) => Container(
              color: const Color(0xFFE8E8E8),
              child: Icon(LucideIcons.imageOff, size: 48, color: const Color(0xFF94A3B8)),
            ),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black38],
              ),
            ),
          ),
        ),
        if (urls.length > 1)
          Positioned(
            bottom: 16,
            left: 0, right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(urls.length, (i) {
                final active = i == _galleryIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? Colors.white : Colors.white54,
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget buildReviewsSection() {
    if (_reviews.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Text(
          'No reviews yet.',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: ShadcnTheme.mutedForeground,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _reviews.take(8).map((r) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ShadcnTheme.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: ShadcnTheme.primary.withOpacity(0.1),
                      child: Text(
                        (r.clientName ?? '?').characters.first.toUpperCase(),
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w800,
                          color: ShadcnTheme.primary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        r.clientName ?? 'Client',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: ShadcnTheme.foreground,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (i) => Icon(
                        i < r.rating ? LucideIcons.star : LucideIcons.star,
                        size: 12,
                        color: i < r.rating ? const Color(0xFFFFA12E) : ShadcnTheme.border,
                      )),
                    ),
                  ],
                ),
                if ((r.comment ?? '').isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    r.comment!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: ShadcnTheme.foreground,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ],
                if (r.createdAt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('dd MMM yyyy', 'en_US').format(r.createdAt!),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: ShadcnTheme.mutedForeground,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _HighlightItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HighlightItem(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ShadcnTheme.primary,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme.dart';
import '../core/services/shop_service.dart';
import '../core/models/shop_model.dart';
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String _selectedCity = 'All cities';
  final _searchController = TextEditingController();
  bool _showCityDropdown = false;
  bool _isLoading = true;
  List<ShopModel> _shops = [];

  // Temporary list from mock_data UI - assuming we fetch these from an endpoint or keep hardcoded for now:
  final List<String> algerianCities = ['Algiers', 'Oran', 'Constantine', 'All cities']; // Usually from constants

  @override
  void initState() {
    super.initState();
    _fetchShops();
  }

  Future<void> _fetchShops({String? query}) async {
    setState(() => _isLoading = true);
    final filters = {'city': _selectedCity};
    if (query != null && query.isNotEmpty) {
      filters['query'] = query;
    }
    
    // Convert to query string args, map 'Toutes les villes' to null
    final cityParam = _selectedCity == 'All cities' ? null : _selectedCity;
    
    final response = await ShopService().getShops(city: cityParam, query: query);
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (response.success) {
          _shops = (response.data as List).cast<ShopModel>();
        } else {
          // Handle error gracefully if needed
          _shops = [];
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCityChanged(String city) {
    setState(() {
      _selectedCity = city;
      _showCityDropdown = false;
    });
    _fetchShops();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Premium Top Bar & Search ──
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              decoration: BoxDecoration(
                color: ShadcnTheme.card,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
                boxShadow: ShadcnTheme.shadowSm,
                border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
              ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Location',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF94A3B8), letterSpacing: 1),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _showCityDropdown = !_showCityDropdown),
                              child: Row(
                                children: [
                                  Text(
                                    _selectedCity,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF185C5C)),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(LucideIcons.chevronDown, size: 16, color: Color(0xFFFFA12E)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        _CircleActionBtn(icon: LucideIcons.bell, onTap: () {}),
                        const SizedBox(width: 12),
                        _CircleActionBtn(icon: LucideIcons.sliders, onTap: () {}),
                      ],
                    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),
                    const SizedBox(height: 24),
                    Text(
                      'Find your style',
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: ShadcnTheme.foreground,
                      ),
                    ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1, end: 0),
                    const SizedBox(height: 20),
                    // Premium Search Bar
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: ShadcnTheme.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: ShadcnTheme.border),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          Icon(LucideIcons.search, size: 20, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (v) => _fetchShops(query: v),
                              style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: ShadcnTheme.foreground),
                              decoration: InputDecoration(
                                hintText: 'Barber, shop or district...',
                                hintStyle: GoogleFonts.inter(color: ShadcnTheme.mutedForeground, fontSize: 15, fontWeight: FontWeight.w500),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: Icon(LucideIcons.xCircle, size: 18, color: Color(0xFF94A3B8)),
                                onPressed: () {
                                  _searchController.clear();
                                  _fetchShops();
                                },
                            ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 200.ms).scale(begin: const Offset(0.98, 0.98)),
                  ],
                ),
            ),

            // City dropdown overlay
            if (_showCityDropdown)
              Container(
                margin: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                constraints: const BoxConstraints(maxHeight: 240),
                decoration: BoxDecoration(
                  color: ShadcnTheme.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ShadcnTheme.border),
                  boxShadow: ShadcnTheme.shadowMd,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: algerianCities.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF6F6F6)),
                    itemBuilder: (_, i) {
                      final city = algerianCities[i];
                      final isSelected = city == _selectedCity;
                      return InkWell(
                        onTap: () => _onCityChanged(city),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          child: Row(
                            children: [
                              Text(
                                city,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  color: isSelected ? const Color(0xFFFFA12E) : const Color(0xFF185C5C),
                                ),
                              ),
                              const Spacer(),
                              if (isSelected) Icon(LucideIcons.check, size: 18, color: Color(0xFFFFA12E)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

            // ── Results ──
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFA12E), strokeWidth: 3))
                  : _shops.isEmpty
                      ? _EmptyState()
                      : RefreshIndicator(
                          color: const Color(0xFFFFA12E),
                          onRefresh: () => _fetchShops(),
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                            physics: const BouncingScrollPhysics(),
                            itemCount: _shops.length + 1,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 20),
                                  child: Row(
                                    children: [
                                      Text(
                                        '${_shops.length} SHOPS AVAILABLE',
                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF94A3B8), letterSpacing: 1),
                                      ),
                                      const Spacer(),
                                      Icon(LucideIcons.info, size: 14, color: Color(0xFF94A3B8)),
                                    ],
                                  ),
                                );
                              }
                              final shop = _shops[index - 1];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _ShopListCard(shop: shop, onTap: () {
                                  HapticFeedback.lightImpact();
                                  context.push('/shop/${shop.id}');
                                }),
                              ).animate().fadeIn(delay: (index * 100 + 300).ms, duration: 450.ms).slideY(begin: 0.1, end: 0);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopListCard extends StatelessWidget {
  final dynamic shop;
  final VoidCallback onTap;
  const _ShopListCard({required this.shop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ShadcnTheme.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
          boxShadow: ShadcnTheme.shadowSm,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                ShopService.resolveImageUrl(shop.imageUrl ?? ''),
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 90,
                  height: 90,
                  color: const Color(0xFFF6F6F6),
                  child: Icon(LucideIcons.store, color: Color(0xFFCBD5E1), size: 32),
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          shop.name,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Color(0xFF185C5C), letterSpacing: -0.5),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: (shop.isOpen ? const Color(0xFF10B981) : const Color(0xFFF43F5E)).withOpacity(0.1), 
                          borderRadius: BorderRadius.circular(10)
                        ),
                        child: Text(
                          shop.isOpen ? 'OPEN' : 'CLOSED', 
                          style: TextStyle(
                            fontSize: 10, 
                            fontWeight: FontWeight.w900, 
                            color: shop.isOpen ? const Color(0xFF10B981) : const Color(0xFFF43F5E), 
                            letterSpacing: 0.5
                          )
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFA12E)),
                      const SizedBox(width: 4),
                      Text('${shop.rating}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF185C5C))),
                      const SizedBox(width: 12),
                      Icon(LucideIcons.mapPin, size: 12, color: Color(0xFF94A3B8)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${shop.district ?? ""}${shop.district != null && shop.city != null ? ", " : ""}${shop.city ?? ""}',
                          style: const TextStyle(fontSize: 13, color: Color(0xFF797979), fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _AmenityIcon(LucideIcons.scissors),
                      const SizedBox(width: 8),
                      _AmenityIcon(LucideIcons.wifi),
                      const SizedBox(width: 8),
                      _AmenityIcon(LucideIcons.coffee),
                      const Spacer(),
                      Text(
                        'VIEW DETAILS',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFFFFA12E), letterSpacing: 1),
                      ),
                      const SizedBox(width: 4),
                      Icon(LucideIcons.chevronRight, size: 12, color: Color(0xFFFFA12E)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmenityIcon extends StatelessWidget {
  final IconData icon;
  const _AmenityIcon(this.icon);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(color: const Color(0xFFF6F6F6), borderRadius: BorderRadius.circular(8)),
    child: Icon(icon, size: 12, color: const Color(0xFF797979)),
  );
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(LucideIcons.searchX, size: 40, color: Color(0xFFCBD5E1)),
          ),
          const SizedBox(height: 24),
          Text('No shops found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF185C5C))),
          const SizedBox(height: 8),
          Text('Try changing your filters or\nselecting another city.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500, height: 1.5)),
        ],
      ),
    );
  }
}

class _CircleActionBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleActionBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: ShadcnTheme.muted,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ShadcnTheme.border),
        ),
        child: Icon(icon, size: 18, color: ShadcnTheme.foreground),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../widgets/shop_card.dart';
import '../core/models/shop_model.dart';
import '../core/services/shop_service.dart';
import '../core/services/user_service.dart';
import '../core/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final List<String> _filters = ['All', 'Near me', 'Top rated', 'Open'];
  int _activeFilter = 0;
  bool _isLoading = true;
  String? _error;
  List<ShopModel> _shops = [];
  String _firstName = 'Welcome';

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    _fetchUser();
    await _fetchShops();
  }

  Future<void> _fetchUser() async {
    final res = await UserService().getMe();
    if (mounted && res.success && res.data != null) {
      final name = (res.data as dynamic).fullName as String;
      setState(() => _firstName = name.split(' ').first);
    }
  }

  Future<void> _fetchShops([String? query]) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final res = await ShopService().getShops(query: query);
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (res.success && res.data != null) {
          _shops = (res.data as List).cast<ShopModel>();
        } else {
          _error = res.message ?? "Loading error";
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShadcnTheme.background,
      body: RefreshIndicator(
        color: const Color(0xFFFFA12E),
        onRefresh: _fetchShops,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: ShadcnTheme.primary,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24), // ← was (24,16,24,28)
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Greeting
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Hello, $_firstName',
                                      style: GoogleFonts.inter(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.6,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Icon(LucideIcons.hand, color: const Color(0xFFFFA12E), size: 22),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Find your favorite shop',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: Colors.white.withOpacity(0.65),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            Stack(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFA12E).withOpacity(0.18),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(LucideIcons.user, color: const Color(0xFFFFA12E), size: 18),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    width: 9,
                                    height: 9,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF10B981),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16), // ← was 20

                        // Search
                        Container(
                          height: 48, // ← was 54
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white.withOpacity(0.18)),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 14),
                              Icon(LucideIcons.search, size: 17, color: Colors.white.withOpacity(0.55)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (v) {
                                    _fetchShops(v);
                                  },
                                  style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                                  decoration: InputDecoration(
                                    hintText: 'Search by name or city...',
                                    hintStyle: GoogleFonts.inter(
                                      color: Colors.white.withOpacity(0.45),
                                      fontSize: 14,
                                    ),
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                    filled: false,
                                  ),
                                ),
                              ),
                              if (_searchController.text.isNotEmpty)
                                GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    _fetchShops();
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: Icon(LucideIcons.xCircle,
                                        size: 15, color: Colors.white.withOpacity(0.5)),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12), // ← was 16

                        // Filter chips
                        SizedBox(
                          height: 34, // ← was 36
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _filters.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final active = _activeFilter == i;
                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _activeFilter = i);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  curve: Curves.easeOutCubic,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? ShadcnTheme.accent
                                        : Colors.white.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(100),
                                    border: Border.all(
                                      color: active
                                          ? ShadcnTheme.accent
                                          : Colors.white.withOpacity(0.18),
                                    ),
                                  ),
                                  child: Text(
                                    _filters[i],
                                    style: GoogleFonts.inter(
                                      color: active
                                          ? ShadcnTheme.primaryForeground
                                          : Colors.white.withOpacity(0.7),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            if (_isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator(color: Color(0xFFFFA12E))),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(LucideIcons.wifiOff, size: 44, color: const Color(0xFFCBD5E1)),
                      const SizedBox(height: 14),
                      Text(_error!,
                          style: GoogleFonts.inter(color: ShadcnTheme.mutedForeground)),
                    ],
                  ),
                ),
              )
            else ...[
              // Stats row
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0), // ← was (24,24,24,0)
                  child: Row(
                    children: [
                      _StatCard(
                        value: '${_shops.length}',
                        label: 'Shops',
                        icon: LucideIcons.store,
                        color: const Color(0xFF3B82F6),
                      ),
                      const SizedBox(width: 10),
                      _StatCard(
                        value: '4.8',
                        label: 'Avg. Rating',
                        icon: LucideIcons.star,
                        color: const Color(0xFFFFA12E),
                      ),
                      const SizedBox(width: 10),
                      _StatCard(
                        value: '48',
                        label: 'Cities',
                        icon: LucideIcons.map,
                        color: const Color(0xFF10B981),
                      ),
                    ],
                  ),
                ),
              ),

              // Featured
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 0, 0), // ← was (24,28,0,0)
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Featured Shops',
                              style: GoogleFonts.inter(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: ShadcnTheme.foreground,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              'See all',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFFFA12E),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12), // ← was 16
                      SizedBox(
                        height: 180, // ← was 190
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(right: 20),
                          itemCount: _shops.length.clamp(0, 5),
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final shop = _shops[index];
                            return ShopCard(
                              name: shop.name,
                              imagePath: shop.imageUrl ?? '',
                              rating: shop.rating ?? 4.5,
                              distance: '0.8 km',
                              onTap: () => context.push('/home/shop/${shop.id}'),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Nearby
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8), // ← was (24,28,24,8)
                  child: Text(
                    'Nearby Shops',
                    style: GoogleFonts.inter(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: ShadcnTheme.foreground,
                      letterSpacing: -0.4,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final shop = _shops[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10), // ← was 12
                        child: _ShopListTile(
                          shop: shop,
                          onTap: () => context.push('/home/shop/${shop.id}'),
                        ),
                      );
                    },
                    childCount: _shops.length,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 11), // ← was (14,12)
        decoration: BoxDecoration(
          color: ShadcnTheme.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
          boxShadow: ShadcnTheme.shadowSm,
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 15),
            ),
            const SizedBox(width: 7),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: ShadcnTheme.foreground,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    color: ShadcnTheme.mutedForeground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopListTile extends StatelessWidget {
  final dynamic shop;
  final VoidCallback onTap;

  const _ShopListTile({required this.shop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11), // ← was all(14)
        decoration: BoxDecoration(
          color: ShadcnTheme.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ShadcnTheme.border.withOpacity(0.5)),
          boxShadow: ShadcnTheme.shadowSm,
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                ShopService.resolveImageUrl(shop.imageUrl ?? ''),
                height: 66,
                width: 66,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 66,
                  width: 66,
                  color: const Color(0xFFF6F6F6),
                  child: Icon(LucideIcons.image, color: ShadcnTheme.border),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          shop.name,
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: const Color(0xFF185C5C),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: (shop.isOpen == true
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF43F5E))
                              .withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          shop.isOpen == true ? 'Open' : 'Closed',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: shop.isOpen == true
                                ? const Color(0xFF10B981)
                                : const Color(0xFFF43F5E),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(LucideIcons.star, size: 13, color: const Color(0xFFFFA12E)),
                      const SizedBox(width: 3),
                      Text(
                        '${shop.rating ?? 4.5}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF185C5C),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(LucideIcons.mapPin, size: 11, color: const Color(0xFF94A3B8)),
                      const SizedBox(width: 3),
                      Text(
                        shop.city ?? 'Algiers',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: ShadcnTheme.mutedForeground,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(LucideIcons.clock, size: 11, color: const Color(0xFF94A3B8)),
                      const SizedBox(width: 3),
                      Text(
                        'Until 20:00',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: ShadcnTheme.mutedForeground,
                        ),
                      ),
                      const Spacer(),
                      Icon(LucideIcons.chevronRight, size: 11, color: ShadcnTheme.border),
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

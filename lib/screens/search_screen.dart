import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import '../core/services/shop_service.dart';
import '../core/models/shop_model.dart';
import '../widgets/shop_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  bool _isLoading = false;
  List<ShopModel> _searchResults = [];
  String? _lastQuery;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);
    final res = await ShopService().getShops(query: query);
    
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (res.success && res.data != null) {
          _searchResults = (res.data as List).cast<ShopModel>();
        } else {
          _searchResults = [];
        }
      });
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
        title: Container(
          height: 44,
          decoration: BoxDecoration(
            color: ShadcnTheme.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ShadcnTheme.border),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            onChanged: (v) {
              // Debounce search
              if (_lastQuery == v) return;
              _lastQuery = v;
              _performSearch(v);
            },
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              hintText: 'Search for a barber, shop...',
              hintStyle: GoogleFonts.inter(color: ShadcnTheme.mutedForeground, fontSize: 14),
              prefixIcon: Icon(LucideIcons.search, size: 16, color: ShadcnTheme.primary),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            TextButton(
              onPressed: () {
                _searchController.clear();
                _performSearch('');
              },
              child: Text('Cancel', style: TextStyle(color: ShadcnTheme.primary)),
            ),
          const SizedBox(width: 8),
        ],
        shape: Border(bottom: BorderSide(color: ShadcnTheme.border.withOpacity(0.5))),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFA12E)))
          : _searchController.text.isEmpty
              ? _RecentSearches()
              : _searchResults.isEmpty
                  ? _NoResults()
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final shop = _searchResults[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _SearchListCard(
                            shop: shop,
                            onTap: () => context.push('/shop/${shop.id}'),
                          ),
                        ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, end: 0);
                      },
                    ),
    );
  }
}

class _SearchListCard extends StatelessWidget {
  final ShopModel shop;
  final VoidCallback onTap;

  const _SearchListCard({required this.shop, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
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
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 60,
                  height: 60,
                  color: ShadcnTheme.muted,
                  child: Icon(LucideIcons.store, color: ShadcnTheme.mutedForeground, size: 24),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shop.name,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: const Color(0xFF185C5C),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(LucideIcons.mapPin, size: 10, color: ShadcnTheme.mutedForeground),
                      const SizedBox(width: 4),
                      Text(
                        '${shop.district}, ${shop.city}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: ShadcnTheme.mutedForeground,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 14, color: Color(0xFFFFA12E)),
                    const SizedBox(width: 2),
                    Text(
                      '${shop.rating}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'DETAILS',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: ShadcnTheme.primary,
                    letterSpacing: 0.5,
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

class _RecentSearches extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SUGGESTIONS',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: ShadcnTheme.mutedForeground,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 16),
          _buildSuggestionTile('Barber in Algiers Center'),
          _buildSuggestionTile('Top rated shops'),
          _buildSuggestionTile('Classic men\'s haircut'),
          _buildSuggestionTile('Barber open now'),
        ],
      ),
    );
  }

  Widget _buildSuggestionTile(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(LucideIcons.trendingUp, size: 16, color: ShadcnTheme.mutedForeground.withOpacity(0.5)),
          const SizedBox(width: 12),
          Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF185C5C),
            ),
          ),
          const Spacer(),
          Icon(LucideIcons.arrowUpLeft, size: 14, color: ShadcnTheme.mutedForeground.withOpacity(0.5)),
        ],
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.searchX, size: 48, color: ShadcnTheme.mutedForeground.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'No results found',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: ShadcnTheme.foreground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Check the spelling or try other words.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: ShadcnTheme.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

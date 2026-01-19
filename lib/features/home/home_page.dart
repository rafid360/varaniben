import 'package:flutter/material.dart';
import '../../core/models/ad.dart';
import '../../core/services/api_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/widgets.dart';
import '../ad_detail/ad_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final List<Ad> _ads = [];

  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  String? _selectedCategory;
  String? _error;
  String _searchQuery = '';

  final List<Map<String, dynamic>> _categories = [
    {'id': null, 'name': 'সব', 'icon': Icons.grid_view},
    {'id': 'family', 'name': 'ফ্যামিলি', 'icon': Icons.family_restroom},
    {'id': 'bachelor', 'name': 'ব্যাচেলর', 'icon': Icons.person},
    {'id': 'sublet', 'name': 'সাবলেট', 'icon': Icons.add_home},
    {'id': 'hostel', 'name': 'হোস্টেল', 'icon': Icons.apartment},
    {'id': 'shop', 'name': 'দোকান', 'icon': Icons.storefront},
    {'id': 'office', 'name': 'অফিস', 'icon': Icons.business},
  ];

  @override
  void initState() {
    super.initState();
    _loadAds();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadAds({bool refresh = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
      if (refresh) {
        _ads.clear();
        _currentPage = 1;
        _hasMore = true;
      }
    });

    try {
      final response = await ApiService.getAds(
        page: _currentPage,
        limit: 20,
        propertyType: _selectedCategory,
      );

      final List<dynamic> adsJson = response['ads'] ?? [];
      final int totalPages = response['totalPages'] ?? 1;

      // Filter by search query locally if needed
      List<Ad> newAds = adsJson.map((json) => Ad.fromJson(json)).toList();

      if (_searchQuery.isNotEmpty) {
        newAds = newAds.where((ad) {
          final query = _searchQuery.toLowerCase();
          return ad.title.toLowerCase().contains(query) ||
              ad.location.displayText.toLowerCase().contains(query) ||
              (ad.description?.toLowerCase().contains(query) ?? false);
        }).toList();
      }

      setState(() {
        _ads.addAll(newAds);
        _hasMore = _currentPage < totalPages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'বিজ্ঞাপন লোড করতে সমস্যা হয়েছে';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    _currentPage++;
    await _loadAds();
  }

  void _onCategorySelected(String? category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
    });
    _loadAds(refresh: true);
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
    });
    _loadAds(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Fixed Header
          _buildHeader(),
          // Category Filter
          _buildCategoryFilter(),
          // Ad List
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
      decoration: BoxDecoration(
        color: AppColors.primary,
      ),
      child: Column(
        children: [
          // App Bar with Logo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(
                  'assets/logo.png',
                  height: 36,
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                ),
              ],
            ),
          ),
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: _onSearch,
                style: AppTextStyles.bodyMedium.copyWith(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'এলাকা, জেলা বা শিরোনাম দিয়ে খুঁজুন...',
                  hintStyle: AppTextStyles.hint.copyWith(fontSize: 13),
                  prefixIcon: Icon(Icons.search, color: AppColors.textHint, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: AppColors.textHint, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _onSearch('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      color: Colors.white,
      child: SizedBox(
        height: 48,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];
            final isSelected = _selectedCategory == category['id'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => _onCategorySelected(category['id']),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        category['icon'] as IconData,
                        size: 14,
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        category['name'] as String,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_error != null && _ads.isEmpty) {
      return _buildErrorState();
    }

    if (_ads.isEmpty && !_isLoading) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => _loadAds(refresh: true),
      color: AppColors.primary,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(12),
        itemCount: _ads.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _ads.length) {
            return _buildLoadingIndicator();
          }
          return AdCard(
            ad: _ads[index],
            onTap: () => _navigateToDetail(_ads[index]),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.home_work_outlined,
            size: 80,
            color: AppColors.border,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'কোনো ফলাফল পাওয়া যায়নি'
                : _selectedCategory != null
                    ? 'এই ক্যাটাগরিতে কোনো বিজ্ঞাপন নেই'
                    : 'কোনো বিজ্ঞাপন নেই',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty ? 'অন্য কিছু দিয়ে খুঁজুন' : 'প্রথম বিজ্ঞাপন দিন!',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 64,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 16),
          Text(
            _error!,
            style: AppTextStyles.bodyMedium,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _loadAds(refresh: true),
            icon: const Icon(Icons.refresh),
            label: const Text('আবার চেষ্টা করুন'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  void _navigateToDetail(Ad ad) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdDetailPage(ad: ad),
      ),
    );
  }
}

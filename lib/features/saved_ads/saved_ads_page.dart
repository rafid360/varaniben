import 'package:flutter/material.dart';
import '../../core/models/ad.dart';
import '../../core/services/api_service.dart';
import '../../core/services/saved_ads_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/ad_card.dart';
import '../ad_detail/ad_detail_page.dart';

class SavedAdsPage extends StatefulWidget {
  const SavedAdsPage({super.key});

  @override
  State<SavedAdsPage> createState() => _SavedAdsPageState();
}

class _SavedAdsPageState extends State<SavedAdsPage> {
  List<Ad> _ads = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSavedAds();
  }

  Future<void> _loadSavedAds() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final savedIds = await SavedAdsService.getSavedAdIds();

      if (savedIds.isEmpty) {
        setState(() {
          _ads = [];
          _isLoading = false;
        });
        return;
      }

      // Fetch each saved ad
      final List<Ad> ads = [];
      for (final id in savedIds) {
        try {
          final data = await ApiService.getAdById(id);
          ads.add(Ad.fromJson(data));
        } catch (e) {
          // Ad might have been deleted, remove from saved
          await SavedAdsService.unsaveAd(id);
        }
      }

      setState(() {
        _ads = ads;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'সেভ করা বিজ্ঞাপন লোড করতে সমস্যা হয়েছে';
        _isLoading = false;
      });
    }
  }

  Future<void> _unsaveAd(Ad ad) async {
    await SavedAdsService.unsaveAd(ad.id);
    setState(() {
      _ads.removeWhere((a) => a.id == ad.id);
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('বিজ্ঞাপন সেভ থেকে সরানো হয়েছে'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text('সেভ করা এড', style: AppTextStyles.appBarTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(_error!, style: AppTextStyles.bodyMedium),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSavedAds,
              child: const Text('আবার চেষ্টা করুন'),
            ),
          ],
        ),
      );
    }

    if (_ads.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_outline, size: 80, color: AppColors.border),
            const SizedBox(height: 16),
            Text(
              'কোনো সেভ করা বিজ্ঞাপন নেই',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'পছন্দের বিজ্ঞাপন সেভ করুন!',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSavedAds,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _ads.length,
        itemBuilder: (context, index) {
          final ad = _ads[index];
          return Dismissible(
            key: Key(ad.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => _unsaveAd(ad),
            child: AdCard(
              ad: ad,
              onTap: () => _navigateToDetail(ad),
            ),
          );
        },
      ),
    );
  }

  void _navigateToDetail(Ad ad) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdDetailPage(ad: ad)),
    ).then((_) => _loadSavedAds()); // Refresh when returning
  }
}

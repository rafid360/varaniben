import 'package:flutter/material.dart';
import '../../../core/models/ad_post_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class Step1Category extends StatefulWidget {
  final AdPostData adData;
  final VoidCallback onNext;

  const Step1Category({
    super.key,
    required this.adData,
    required this.onNext,
  });

  @override
  State<Step1Category> createState() => _Step1CategoryState();
}

class _Step1CategoryState extends State<Step1Category> {
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.adData.category;
  }

  void _selectCategory(AdCategory category) {
    setState(() {
      _selectedCategory = category.id;
      widget.adData.category = category.id;
      widget.adData.categoryBn = category.bnName;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting
                Text(
                  'Hello, ${widget.adData.userPhone ?? 'User'}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'আপনার বিজ্ঞাপন পোস্ট এর জন্য নিচের যেকোনো একটি ক্যাটাগরি বেছে নিন',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                // Category Grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1,
                  children: AdCategory.categories.map((category) {
                    final isSelected = _selectedCategory == category.id;
                    return _CategoryCard(
                      category: category,
                      isSelected: isSelected,
                      onTap: () => _selectCategory(category),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        // Next Button
        _buildNextButton(),
      ],
    );
  }

  Widget _buildNextButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _selectedCategory != null ? widget.onNext : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.border,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'পরবর্তী',
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final AdCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  IconData _getIcon() {
    switch (category.id) {
      case 'family':
        return Icons.family_restroom;
      case 'bachelor':
        return Icons.person;
      case 'sublet':
        return Icons.add_home;
      case 'hostel':
        return Icons.apartment;
      case 'shop':
        return Icons.storefront;
      case 'office':
        return Icons.business;
      default:
        return Icons.home;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getIcon(),
              size: 32,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: 8),
            Text(
              category.bnName,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

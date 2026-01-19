import 'package:flutter/material.dart';
import '../../core/models/ad_post_data.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'steps/step1_category.dart';
import 'steps/step2_location.dart';
import 'steps/step3_details.dart';
import 'steps/step4_images_pricing.dart';
import 'steps/step5_review.dart';

class PostAdFlow extends StatefulWidget {
  const PostAdFlow({super.key});

  @override
  State<PostAdFlow> createState() => _PostAdFlowState();
}

class _PostAdFlowState extends State<PostAdFlow> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final AdPostData _adData = AdPostData();

  final List<String> _stepTitles = [
    'ক্যাটাগরি',
    'লোকেশন',
    'বিবরণ',
    'ছবি ও মূল্য',
    'রিভিউ',
  ];

  @override
  void initState() {
    super.initState();
    // Set user info from AuthService
    final auth = AuthService.instance;
    if (auth.isLoggedIn) {
      _adData.userId = auth.userId;
      _adData.userPhone = auth.currentUser?.phone;
    }
  }

  void _nextStep() {
    if (_currentStep < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep++);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentStep--);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: _previousStep,
        ),
        title: Text(_stepTitles[_currentStep], style: AppTextStyles.appBarTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          _buildProgressIndicator(),
          // Page content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                Step1Category(
                  adData: _adData,
                  onNext: _nextStep,
                ),
                Step2Location(
                  adData: _adData,
                  onNext: _nextStep,
                ),
                Step3Details(
                  adData: _adData,
                  onNext: _nextStep,
                ),
                Step4ImagesPricing(
                  adData: _adData,
                  onNext: _nextStep,
                ),
                Step5Review(
                  adData: _adData,
                  onSubmitSuccess: () {
                    Navigator.pop(context, true);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      color: Colors.white,
      child: Row(
        children: List.generate(5, (index) {
          final isCompleted = index < _currentStep;
          final isCurrent = index == _currentStep;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: isCompleted || isCurrent
                          ? AppColors.primary
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (index < 4) const SizedBox(width: 4),
              ],
            ),
          );
        }),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

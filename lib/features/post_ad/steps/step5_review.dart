import 'package:flutter/material.dart';
import '../../../core/models/ad_post_data.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class Step5Review extends StatefulWidget {
  final AdPostData adData;
  final VoidCallback onSubmitSuccess;

  const Step5Review({
    super.key,
    required this.adData,
    required this.onSubmitSuccess,
  });

  @override
  State<Step5Review> createState() => _Step5ReviewState();
}

class _Step5ReviewState extends State<Step5Review> {
  bool _isSubmitting = false;
  String? _error;

  Future<void> _submitAd() async {
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      // Upload images first
      if (widget.adData.imageFiles.isNotEmpty) {
        final imageUrls = await ApiService.uploadMultipleImages(
          widget.adData.imageFiles,
        );
        widget.adData.uploadedImageUrls = imageUrls;
      }

      // Create ad
      await ApiService.createAd(widget.adData.toJson());

      if (mounted) {
        // Show success dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 64,
                ),
                const SizedBox(height: 16),
                Text(
                  'বিজ্ঞাপন সফলভাবে পোস্ট হয়েছে!',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'আপনার বিজ্ঞাপন এখন সবার জন্য দৃশ্যমান',
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onSubmitSuccess();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('ঠিক আছে', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      debugPrint('Ad submission error: $e');
      setState(() {
        _error = 'বিজ্ঞাপন পোস্ট করতে সমস্যা হয়েছে: $e';
        _isSubmitting = false;
      });
    }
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
                Text(
                  'আপনার বিজ্ঞাপন রিভিউ করুন',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),

                // Images Preview
                if (widget.adData.imageFiles.isNotEmpty) ...[
                  SizedBox(
                    height: 200,
                    child: PageView.builder(
                      itemCount: widget.adData.imageFiles.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: FileImage(widget.adData.imageFiles[index]),
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      '${widget.adData.imageFiles.length}টি ছবি',
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Ad Details Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        widget.adData.title ?? '',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Price
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '৳ ${widget.adData.price ?? 0}/মাস',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const Divider(height: 24),

                      // Details
                      _buildDetailRow('ক্যাটাগরি', widget.adData.categoryBn ?? ''),
                      _buildDetailRow(
                        'লোকেশন',
                        [
                          widget.adData.areaDetails,
                          widget.adData.upazilaBnName,
                          widget.adData.districtBnName,
                          widget.adData.divisionBnName,
                        ].where((e) => e != null && e.isNotEmpty).join(', '),
                      ),
                      if (widget.adData.bedrooms != null)
                        _buildDetailRow('বেডরুম', '${widget.adData.bedrooms}টি'),
                      if (widget.adData.bathrooms != null)
                        _buildDetailRow('বাথরুম', '${widget.adData.bathrooms}টি'),
                      if (widget.adData.size != null)
                        _buildDetailRow('আয়তন', '${widget.adData.size} বর্গফুট'),

                      if (widget.adData.description?.isNotEmpty == true) ...[
                        const Divider(height: 24),
                        Text(
                          'বিবরণ',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.adData.description!,
                          style: AppTextStyles.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),

                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        _buildSubmitButton(),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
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
            onPressed: _isSubmitting ? null : _submitAd,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              disabledBackgroundColor: AppColors.border,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'বিজ্ঞাপন পোস্ট করুন',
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

import 'package:flutter/material.dart';
import '../../../core/models/ad_post_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class Step3Details extends StatefulWidget {
  final AdPostData adData;
  final VoidCallback onNext;

  const Step3Details({
    super.key,
    required this.adData,
    required this.onNext,
  });

  @override
  State<Step3Details> createState() => _Step3DetailsState();
}

class _Step3DetailsState extends State<Step3Details> {
  int _bedrooms = 1;
  int _bathrooms = 1;
  final TextEditingController _sizeController = TextEditingController();
  final List<String> _selectedAmenities = [];

  final List<Map<String, dynamic>> _amenitiesList = [
    {'id': 'wifi', 'name': 'ওয়াইফাই', 'icon': Icons.wifi},
    {'id': 'ac', 'name': 'এসি', 'icon': Icons.ac_unit},
    {'id': 'parking', 'name': 'পার্কিং', 'icon': Icons.local_parking},
    {'id': 'gas', 'name': 'গ্যাস', 'icon': Icons.local_fire_department},
    {'id': 'water', 'name': 'পানি', 'icon': Icons.water_drop},
    {'id': 'electricity', 'name': 'বিদ্যুৎ', 'icon': Icons.electrical_services},
    {'id': 'lift', 'name': 'লিফট', 'icon': Icons.elevator},
    {'id': 'generator', 'name': 'জেনারেটর', 'icon': Icons.power},
    {'id': 'security', 'name': 'সিকিউরিটি', 'icon': Icons.security},
    {'id': 'cctv', 'name': 'সিসিটিভি', 'icon': Icons.videocam},
    {'id': 'balcony', 'name': 'বারান্দা', 'icon': Icons.balcony},
    {'id': 'rooftop', 'name': 'ছাদ', 'icon': Icons.roofing},
  ];

  @override
  void initState() {
    super.initState();
    _bedrooms = widget.adData.bedrooms ?? 1;
    _bathrooms = widget.adData.bathrooms ?? 1;
    _sizeController.text = widget.adData.size?.toString() ?? '';
    _selectedAmenities.addAll(widget.adData.amenities);
  }

  void _updateData() {
    widget.adData.bedrooms = _bedrooms;
    widget.adData.bathrooms = _bathrooms;
    widget.adData.size = int.tryParse(_sizeController.text);
    widget.adData.amenities = _selectedAmenities;
  }

  bool get _canProceed => _bedrooms > 0 && _bathrooms > 0;

  @override
  Widget build(BuildContext context) {
    // Check if category needs room details
    final bool showRoomDetails = widget.adData.category != 'shop' &&
        widget.adData.category != 'office' &&
        widget.adData.category != 'land';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'সম্পত্তির বিবরণ দিন',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),

                if (showRoomDetails) ...[
                  // Bedrooms
                  _buildCounterSection(
                    label: 'বেডরুম',
                    value: _bedrooms,
                    onIncrement: () => setState(() => _bedrooms++),
                    onDecrement: () {
                      if (_bedrooms > 1) setState(() => _bedrooms--);
                    },
                  ),
                  const SizedBox(height: 20),

                  // Bathrooms
                  _buildCounterSection(
                    label: 'বাথরুম',
                    value: _bathrooms,
                    onIncrement: () => setState(() => _bathrooms++),
                    onDecrement: () {
                      if (_bathrooms > 1) setState(() => _bathrooms--);
                    },
                  ),
                  const SizedBox(height: 20),
                ],

                // Size
                _buildLabel('আয়তন (বর্গফুট) - ঐচ্ছিক'),
                const SizedBox(height: 8),
                TextField(
                  controller: _sizeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'যেমন: 850',
                    hintStyle: AppTextStyles.hint,
                    suffixText: 'বর্গফুট',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Amenities
                _buildLabel('সুবিধাসমূহ (ঐচ্ছিক)'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _amenitiesList.map((amenity) {
                    final isSelected = _selectedAmenities.contains(amenity['id']);
                    return FilterChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            amenity['icon'] as IconData,
                            size: 16,
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            amenity['name'] as String,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedAmenities.add(amenity['id'] as String);
                          } else {
                            _selectedAmenities.remove(amenity['id']);
                          }
                        });
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      showCheckmark: false,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        _buildNextButton(),
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: AppTextStyles.bodyMedium.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildCounterSection({
    required String label,
    required int value,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            children: [
              _buildCounterButton(
                icon: Icons.remove,
                onTap: onDecrement,
                enabled: value > 1,
              ),
              Container(
                width: 50,
                alignment: Alignment.center,
                child: Text(
                  '$value',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              _buildCounterButton(
                icon: Icons.add,
                onTap: onIncrement,
                enabled: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCounterButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool enabled,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled ? AppColors.primary : AppColors.border,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
      ),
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
            onPressed: _canProceed
                ? () {
                    _updateData();
                    widget.onNext();
                  }
                : null,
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

  @override
  void dispose() {
    _sizeController.dispose();
    super.dispose();
  }
}

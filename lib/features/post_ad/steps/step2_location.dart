import 'package:flutter/material.dart';
import '../../../core/models/ad_post_data.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class Step2Location extends StatefulWidget {
  final AdPostData adData;
  final VoidCallback onNext;

  const Step2Location({
    super.key,
    required this.adData,
    required this.onNext,
  });

  @override
  State<Step2Location> createState() => _Step2LocationState();
}

class _Step2LocationState extends State<Step2Location> {
  List<Map<String, dynamic>> _divisions = [];
  List<Map<String, dynamic>> _districts = [];
  List<Map<String, dynamic>> _upazilas = [];

  bool _loadingDivisions = true;
  bool _loadingDistricts = false;
  bool _loadingUpazilas = false;

  final TextEditingController _areaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDivisions();
    _areaController.text = widget.adData.areaDetails ?? '';
  }

  Future<void> _loadDivisions() async {
    try {
      final divisions = await ApiService.getDivisions();
      setState(() {
        _divisions = divisions;
        _loadingDivisions = false;
      });
    } catch (e) {
      setState(() => _loadingDivisions = false);
    }
  }

  Future<void> _loadDistricts(String divisionId) async {
    setState(() {
      _loadingDistricts = true;
      _districts = [];
      _upazilas = [];
      widget.adData.districtId = null;
      widget.adData.upazilaId = null;
    });

    try {
      final districts = await ApiService.getDistricts(divisionId);
      setState(() {
        _districts = districts;
        _loadingDistricts = false;
      });
    } catch (e) {
      setState(() => _loadingDistricts = false);
    }
  }

  Future<void> _loadUpazilas(String districtId) async {
    setState(() {
      _loadingUpazilas = true;
      _upazilas = [];
      widget.adData.upazilaId = null;
    });

    try {
      final upazilas = await ApiService.getUpazilas(districtId);
      setState(() {
        _upazilas = upazilas;
        _loadingUpazilas = false;
      });
    } catch (e) {
      setState(() => _loadingUpazilas = false);
    }
  }

  void _selectDivision(Map<String, dynamic> division) {
    setState(() {
      widget.adData.divisionId = division['id'];
      widget.adData.divisionName = division['name'];
      widget.adData.divisionBnName = division['bn_name'];
    });
    _loadDistricts(division['id']);
  }

  void _selectDistrict(Map<String, dynamic> district) {
    setState(() {
      widget.adData.districtId = district['id'];
      widget.adData.districtName = district['name'];
      widget.adData.districtBnName = district['bn_name'];
    });
    _loadUpazilas(district['id']);
  }

  void _selectUpazila(Map<String, dynamic> upazila) {
    setState(() {
      widget.adData.upazilaId = upazila['id'];
      widget.adData.upazilaName = upazila['name'];
      widget.adData.upazilaBnName = upazila['bn_name'];
    });
  }

  bool get _canProceed => widget.adData.districtId != null;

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
                  'আপনার সম্পত্তির লোকেশন নির্বাচন করুন',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),

                // Division Dropdown
                _buildDropdownSection(
                  label: 'বিভাগ',
                  hint: 'বিভাগ নির্বাচন করুন',
                  isLoading: _loadingDivisions,
                  items: _divisions,
                  selectedId: widget.adData.divisionId,
                  onSelect: _selectDivision,
                ),
                const SizedBox(height: 16),

                // District Dropdown
                _buildDropdownSection(
                  label: 'জেলা',
                  hint: 'জেলা নির্বাচন করুন',
                  isLoading: _loadingDistricts,
                  items: _districts,
                  selectedId: widget.adData.districtId,
                  onSelect: _selectDistrict,
                  enabled: widget.adData.divisionId != null,
                ),
                const SizedBox(height: 16),

                // Upazila Dropdown
                _buildDropdownSection(
                  label: 'উপজেলা (ঐচ্ছিক)',
                  hint: 'উপজেলা নির্বাচন করুন',
                  isLoading: _loadingUpazilas,
                  items: _upazilas,
                  selectedId: widget.adData.upazilaId,
                  onSelect: _selectUpazila,
                  enabled: widget.adData.districtId != null,
                ),
                const SizedBox(height: 16),

                // Area Details
                _buildLabel('এলাকার বিস্তারিত (ঐচ্ছিক)'),
                const SizedBox(height: 8),
                TextField(
                  controller: _areaController,
                  onChanged: (value) => widget.adData.areaDetails = value,
                  decoration: InputDecoration(
                    hintText: 'যেমন: মিরপুর-১০, রোড নং ৫',
                    hintStyle: AppTextStyles.hint,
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

  Widget _buildDropdownSection({
    required String label,
    required String hint,
    required bool isLoading,
    required List<Map<String, dynamic>> items,
    required String? selectedId,
    required Function(Map<String, dynamic>) onSelect,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: enabled ? Colors.white : AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedId,
                    hint: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(hint, style: AppTextStyles.hint),
                    ),
                    isExpanded: true,
                    icon: const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Icon(Icons.keyboard_arrow_down),
                    ),
                    items: items.map((item) {
                      return DropdownMenuItem<String>(
                        value: item['id'],
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            '${item['bn_name']} (${item['name']})',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: enabled
                        ? (value) {
                            final selected = items.firstWhere(
                              (item) => item['id'] == value,
                            );
                            onSelect(selected);
                          }
                        : null,
                  ),
                ),
        ),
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
            onPressed: _canProceed ? widget.onNext : null,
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
    _areaController.dispose();
    super.dispose();
  }
}

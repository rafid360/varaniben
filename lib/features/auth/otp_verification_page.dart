import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/auth_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/widgets.dart';
import 'name_input_page.dart';

class OtpVerificationPage extends StatefulWidget {
  final String phoneNumber;
  final String? testOtp; // For testing only - remove in production

  const OtpVerificationPage({
    super.key,
    required this.phoneNumber,
    this.testOtp,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // For testing: auto-fill OTP if provided
    if (widget.testOtp != null && widget.testOtp!.length == 6) {
      for (var i = 0; i < 6; i++) {
        _otpControllers[i].text = widget.testOtp![i];
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _otp => _otpControllers.map((c) => c.text).join();

  Future<void> _verifyOtp() async {
    if (_otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('সম্পূর্ণ OTP দিন')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await AuthService.instance.verifyOTP(widget.phoneNumber, _otp);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      // Check if user needs to set their name (new user)
      if (result['needsName'] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const NameInputPage()),
        );
      } else {
        // Navigate back to home after successful login
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['error'] ?? 'OTP ভুল হয়েছে')),
      );
    }
  }

  Future<void> _resendOtp() async {
    setState(() => _isLoading = true);

    final result = await AuthService.instance.requestOTP(widget.phoneNumber);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success'] == true) {
      // For testing: auto-fill new OTP
      if (result['otp'] != null) {
        final newOtp = result['otp'] as String;
        for (var i = 0; i < 6 && i < newOtp.length; i++) {
          _otpControllers[i].text = newOtp[i];
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('নতুন OTP পাঠানো হয়েছে')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['error'] ?? 'OTP পাঠাতে সমস্যা হয়েছে')),
      );
    }
  }

  void _onOtpChanged(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text('প্রোফাইল', style: AppTextStyles.appBarTitle),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title
                Text(
                  'OTP প্রদান করুন',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Phone number display
                Text(
                  widget.phoneNumber,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // OTP input boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(6, (index) {
                    return SizedBox(
                      width: 45,
                      child: TextField(
                        controller: _otpControllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                        ),
                        onChanged: (value) => _onOtpChanged(index, value),
                        onSubmitted: (_) {
                          if (index == 5) _verifyOtp();
                        },
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),

                // Submit button
                AppButton(
                  text: 'সাবমিট',
                  onPressed: _verifyOtp,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 16),

                // Resend OTP
                TextButton(
                  onPressed: _isLoading ? null : _resendOtp,
                  child: Text(
                    'OTP আবার পাঠান',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Terms text
                Text(
                  'by signing up for an account you agree to our Terms & Conditions',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

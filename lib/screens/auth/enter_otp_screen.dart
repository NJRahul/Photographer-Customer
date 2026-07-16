import 'dart:async';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/auth_header.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../routes/app_routes.dart';
import '../../services/api_service.dart';

class EnterOtpScreen extends StatefulWidget {
  const EnterOtpScreen({super.key});

  @override
  State<EnterOtpScreen> createState() => _EnterOtpScreenState();
}

class _EnterOtpScreenState extends State<EnterOtpScreen> {
  final _otpController = TextEditingController();
  int _secondsRemaining = 30;
  bool _canResend = false;
  bool _isLoading = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = 30;
      _canResend = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsRemaining == 0) {
        timer.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _onResend() async {
    if (!_canResend) return;
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final email = args?['email'] as String? ?? '';
    _otpController.clear();
    try {
      final data = await ApiService.sendOtp(email);
      if (!mounted) return;
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Your OTP is: ${data['otp']}'),
          duration: const Duration(seconds: 15),
          backgroundColor: AppColors.buttonBlue,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    }
  }

  void _onConfirm() async {
    final otp = _otpController.text.trim();
    if (otp.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the OTP')),
      );
      return;
    }
    setState(() => _isLoading = true);
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final isSignup = args?['isSignup'] as bool? ?? false;
    final email = args?['email'] as String? ?? '';
    try {
      await ApiService.verifyOtp(email, otp);
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (isSignup) {
        Navigator.pushNamed(
          context,
          AppRoutes.createNewPassword,
          arguments: {
            'isSignup': true,
            'email': email,
            'name': args?['name'],
            'phone': args?['phone'],
          },
        );
      } else {
        Navigator.pushNamed(
          context,
          AppRoutes.createNewPassword,
          arguments: {'isSignup': false, 'email': email},
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const AuthHeader(
              title: 'Enter OTP',
              subtitle: 'OTP has been sent to your registered email ID',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextField(
                      label: 'Enter OTP',
                      hint: 'Enter OTP',
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Text(
                          'Resend OTP in  ',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w400),
                        ),
                        if (!_canResend)
                          Text(
                            '0:${_secondsRemaining.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _canResend ? _onResend : null,
                          child: Text(
                            'Resend',
                            style: TextStyle(
                              color: _canResend ? AppColors.linkBlue : AppColors.textHint,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    PrimaryButton(
                      label: 'Confirm',
                      onPressed: _onConfirm,
                      isLoading: _isLoading,
                    ),
                    const SizedBox(height: 22),
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'Go Back',
                          style: TextStyle(
                            color: AppColors.linkBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

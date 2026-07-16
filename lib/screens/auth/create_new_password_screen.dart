import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../widgets/auth_header.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/primary_button.dart';
import '../../routes/app_routes.dart';
import '../../services/api_service.dart';
import '../../services/session.dart';

class CreateNewPasswordScreen extends StatefulWidget {
  const CreateNewPasswordScreen({super.key});

  @override
  State<CreateNewPasswordScreen> createState() => _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onConfirm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final isSignup = args?['isSignup'] as bool? ?? false;
    final email = args?['email'] as String? ?? '';
    try {
      if (isSignup) {
        final name = args?['name'] as String? ?? '';
        final phone = args?['phone'] as String? ?? '';
        final data = await ApiService.signup(name, email, _passwordController.text, phone);
        Session.set(data['user'] as Map<String, dynamic>);
        Session.setPassword(_passwordController.text);
        if (!mounted) return;
        setState(() => _isLoading = false);
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
      } else {
        await ApiService.resetPassword(email, _passwordController.text);
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset successfully. Please login.'),
            backgroundColor: AppColors.buttonBlue,
          ),
        );
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const AuthHeader(
              title: 'Create New Password',
              subtitle: 'Enter New Password',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        label: 'New Password',
                        hint: 'Enter New Password',
                        controller: _passwordController,
                        obscureText: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Enter a new password';
                          if (v.length < 6) return 'Minimum 6 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      CustomTextField(
                        label: 'Confirm Password',
                        hint: 'Enter Confirm Password',
                        controller: _confirmPasswordController,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Confirm your password';
                          if (v != _passwordController.text) return 'Passwords do not match';
                          return null;
                        },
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
            ),
          ],
        ),
      ),
    );
  }
}

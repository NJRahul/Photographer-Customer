import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../routes/app_routes.dart';
import '../../widgets/inner_page_header.dart';
import '../../widgets/custom_text_field.dart';
import '../../services/session.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _password;

  @override
  void initState() {
    super.initState();
    final fullName = Session.customerName ?? '';
    final spaceIdx = fullName.indexOf(' ');
    final first = spaceIdx >= 0 ? fullName.substring(0, spaceIdx) : fullName;
    final last  = spaceIdx >= 0 ? fullName.substring(spaceIdx + 1) : '';
    _firstName = TextEditingController(text: first);
    _lastName  = TextEditingController(text: last);
    _email     = TextEditingController(text: Session.customerEmail ?? '');
    _phone     = TextEditingController(text: Session.customerPhone ?? '');
    _password  = TextEditingController(text: Session.customerPassword ?? '');
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const InnerPageHeader(title: 'Profile'),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvatarSection(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Basic Information',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700)),
                            GestureDetector(
                              child: const Text('Edit Information',
                                  style: TextStyle(
                                      color: AppColors.linkBlue,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        CustomTextField(
                            label: 'First Name',
                            hint: 'First Name',
                            controller: _firstName),
                        const SizedBox(height: 15),
                        CustomTextField(
                            label: 'Last Name',
                            hint: 'Last Name',
                            controller: _lastName),
                        const SizedBox(height: 15),
                        CustomTextField(
                            label: 'Email ID',
                            hint: 'Email ID',
                            controller: _email,
                            keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 15),
                        CustomTextField(
                            label: 'Phone Number',
                            hint: 'Phone Number',
                            controller: _phone,
                            keyboardType: TextInputType.phone),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Password',
                                style: TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700)),
                            GestureDetector(
                              onTap: () => Navigator.pushNamed(
                                  context, AppRoutes.forgotPassword),
                              child: const Text('Change Password',
                                  style: TextStyle(
                                      color: AppColors.linkBlue,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        CustomTextField(
                            label: 'Password',
                            hint: 'Password',
                            controller: _password,
                            obscureText: true),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () {
                              Session.clear();
                              Navigator.pushNamedAndRemoveUntil(
                                  context, AppRoutes.login, (_) => false);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF07070),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Logout',
                                style: TextStyle(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14)),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarSection() {
    final initial = (Session.customerName ?? '').isNotEmpty
        ? Session.customerName![0].toUpperCase()
        : '?';

    return Container(
      width: double.infinity,
      color: AppColors.headerBg,
      padding: const EdgeInsets.only(bottom: 20),
      child: Center(
        child: Stack(
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                color: AppColors.sectionBg,
              ),
              child: ClipOval(
                child: Container(
                  color: AppColors.buttonBlue,
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                    color: AppColors.buttonBlue, shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt_rounded,
                    color: Colors.white, size: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

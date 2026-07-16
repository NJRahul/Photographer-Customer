import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/enter_otp_screen.dart';
import '../screens/auth/create_new_password_screen.dart';
import '../screens/main/main_shell.dart';
import '../screens/notification/notification_screen.dart';
import '../screens/bookings/order_details_screen.dart';
import '../screens/bookings/order_summary_screen.dart';
import '../screens/bookings/make_payment_screen.dart';
import '../screens/bookings/choose_payment_screen.dart';
import '../screens/requirement/requirement_form_screen.dart';
import '../screens/requirement/shoot_location_screen.dart';
import '../screens/brand_profile/brand_profile_screen.dart';

class AppRoutes {
  // Auth
  static const String login              = '/login';
  static const String signup             = '/signup';
  static const String forgotPassword     = '/forgot-password';
  static const String enterOtp           = '/enter-otp';
  static const String createNewPassword  = '/create-new-password';

  // Main
  static const String home              = '/home';
  static const String orderSummary      = '/order-summary';
  static const String notification      = '/notification';
  static const String orderDetails      = '/order-details';
  static const String makePayment       = '/make-payment';
  static const String choosePayment     = '/choose-payment';
  static const String requirementForm   = '/requirement-form';
  static const String shootLocation     = '/shoot-location';
  static const String brandProfile      = '/brand-profile';

  static Map<String, WidgetBuilder> get routes => {
    login:             (_) => const LoginScreen(),
    signup:            (_) => const SignupScreen(),
    forgotPassword:    (_) => const ForgotPasswordScreen(),
    enterOtp:          (_) => const EnterOtpScreen(),
    createNewPassword: (_) => const CreateNewPasswordScreen(),
    home: (ctx) {
          final tab = (ModalRoute.of(ctx)?.settings.arguments as Map?)?['tab'] as int? ?? 0;
          return MainShell(initialTab: tab);
        },
    orderSummary: (ctx) => OrderSummaryScreen(
          booking: ModalRoute.of(ctx)!.settings.arguments as dynamic,
        ),
    notification:      (_) => const NotificationScreen(),
    orderDetails:      (ctx) => OrderDetailsScreen(
          booking: ModalRoute.of(ctx)!.settings.arguments as dynamic,
        ),
    makePayment:       (ctx) => MakePaymentScreen(
          booking: ModalRoute.of(ctx)!.settings.arguments as dynamic,
        ),
    choosePayment:     (ctx) => ChoosePaymentScreen(
          booking: ModalRoute.of(ctx)!.settings.arguments as dynamic,
        ),
    requirementForm:   (ctx) {
          final args = ModalRoute.of(ctx)!.settings.arguments as Map?;
          return RequirementFormScreen(
            category: args?['category'] ?? 'Sports',
            categoryId: args?['categoryId'] ?? 'all',
          );
        },
    shootLocation:     (_) => const ShootLocationScreen(),
    brandProfile:      (ctx) => BrandProfileScreen(
          studio: ModalRoute.of(ctx)!.settings.arguments as dynamic,
        ),
  };
}

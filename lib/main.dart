import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'services/session.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setUrlStrategy(null);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  Session.restore();
  runApp(const PhotographerApp());
}

class PhotographerApp extends StatelessWidget {
  const PhotographerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photographer Customer App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: Session.isLoggedIn ? AppRoutes.home : AppRoutes.login,
      routes: AppRoutes.routes,
    );
  }
}

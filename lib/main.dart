import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final userName = prefs.getString('user_name') ?? '';

  runApp(CareerGuidanceApp(isLoggedIn: isLoggedIn, userName: userName));
}

class CareerGuidanceApp extends StatelessWidget {
  final bool isLoggedIn;
  final String userName;

  const CareerGuidanceApp({
    super.key,
    required this.isLoggedIn,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'AI Career Guidance',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          home:
              isLoggedIn ? HomeScreen(userName: userName) : const LoginScreen(),
        );
      },
    );
  }
}

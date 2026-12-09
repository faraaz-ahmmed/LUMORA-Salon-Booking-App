import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'views/auth/login_view.dart';
import 'views/auth/signup_view.dart';
import 'views/customer/customer_dashboard.dart';
import 'views/owner/owner_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthViewModel(AuthService())..checkCurrentUser(),
      child: const LumoraApp(),
    ),
  );
}

class LumoraApp extends StatelessWidget {
  const LumoraApp({super.key});

  static const yellow = Color(0xFFFFD700);
  static const black = Color(0xFF080808);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LUMORA Salon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: black,
        colorScheme: const ColorScheme.dark(
          primary: yellow,
          secondary: yellow,
          surface: Color(0xFF171717),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: black,
          foregroundColor: Colors.white,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF171717),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: yellow, width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: yellow,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      ),
      home: const AuthGate(),
      routes: {
        '/login': (_) => const LoginView(),
        '/signup': (_) => const SignupView(),
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    if (vm.isCheckingAuth) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: LumoraApp.yellow)),
      );
    }
    if (vm.currentUser == null) return const LoginView();
    if (vm.userRole == 'owner') return const OwnerDashboard();
    return const CustomerDashboard();
  }
}

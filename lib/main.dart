
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

// Services
import 'services/auth_service.dart';
import 'services/service_service.dart';
import 'services/booking_service.dart';

// ViewModels
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/service_viewmodel.dart';
import 'viewmodels/booking_viewmodel.dart';

// Views
import 'views/auth/login_view.dart';
import 'views/auth/signup_view.dart';
import 'views/customer/customer_dashboard.dart';
import 'views/owner/owner_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const LumoraApp());
}

class LumoraApp extends StatelessWidget {
  const LumoraApp({super.key});

  static const Color black = Color(0xFF080808);
  static const Color darkGrey = Color(0xFF171717);
  static const Color yellow = Color(0xFFFFD700);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(AuthService()),
        ),
        ChangeNotifierProvider(
          create: (_) => ServiceViewModel(ServiceService()),
        ),
        ChangeNotifierProvider(
          create: (_) => BookingViewModel(BookingService()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'LUMORA Salon',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: black,
          primaryColor: yellow,
          colorScheme: const ColorScheme.dark(
            primary: yellow,
            secondary: yellow,
            surface: darkGrey,
            onPrimary: black,
            onSurface: Colors.white,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: black,
            foregroundColor: yellow,
            elevation: 0,
            centerTitle: true,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: yellow,
              foregroundColor: black,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: darkGrey,
            hintStyle: const TextStyle(color: Colors.grey),
            labelStyle: const TextStyle(color: yellow),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: yellow,
                width: 1.5,
              ),
            ),
          ),
          cardTheme: CardThemeData(
            color: darkGrey,
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          textTheme: const TextTheme(
            headlineLarge: TextStyle(
              color: yellow,
              fontWeight: FontWeight.bold,
            ),
            titleLarge: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            bodyMedium: TextStyle(
              color: Colors.white70,
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/login': (context) => const LoginView(),
          '/signup': (context) => const SignupView(),
        },
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const LoadingScreen();
        }

        if (authSnapshot.hasError) {
          return ErrorScreen(
            message: authSnapshot.error.toString(),
          );
        }

        final User? user = authSnapshot.data;

        if (user == null) {
          return const LoginView();
        }

        return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const LoadingScreen();
            }

            if (userSnapshot.hasError) {
              return ErrorScreen(
                message: userSnapshot.error.toString(),
              );
            }

            if (!userSnapshot.hasData ||
                !userSnapshot.data!.exists) {
              return const ErrorScreen(
                message: 'User profile not found in Firestore.',
              );
            }

            final data = userSnapshot.data!.data();

            if (data == null) {
              return const ErrorScreen(
                message: 'User profile data is empty.',
              );
            }

            final role = data['role'];

            if (role == 'owner') {
              return const OwnerDashboard();
            }

            if (role == 'customer') {
              return const CustomerDashboard();
            }

            return const ErrorScreen(
              message: 'Invalid user role.',
            );
          },
        );
      },
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF080808),
      body: Center(
        child: CircularProgressIndicator(
          color: Color(0xFFFFD700),
        ),
      ),
    );
  }
}

class ErrorScreen extends StatelessWidget {
  final String message;

  const ErrorScreen({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Color(0xFFFFD700),
                size: 55,
              ),
              const SizedBox(height: 16),
              const Text(
                'Something went wrong',
                style: TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                },
                child: const Text('Back to Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

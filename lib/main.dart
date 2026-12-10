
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
import 'services/working_hours_service.dart';

// ViewModels
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/service_viewmodel.dart';
import 'viewmodels/booking_viewmodel.dart';
import 'viewmodels/working_hours_viewmodel.dart';

// Models
import 'models/service_model.dart';

// Auth Views
import 'views/auth/login_view.dart';
import 'views/auth/signup_view.dart';

// Customer Views
import 'views/customer/customer_dashboard.dart';
import 'views/customer/customer_bookings_view.dart';
import 'views/customer/booking_view.dart';

// Owner Dashboard
import 'views/owner/owner_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color yellow = Color(0xFFFFD700);
  static const Color black = Color(0xFF080808);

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
        ChangeNotifierProvider(
          create: (_) => WorkingHoursViewModel(
            WorkingHoursService(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'LUMORA',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: black,
          primaryColor: yellow,
          colorScheme: const ColorScheme.dark(
            primary: yellow,
            secondary: yellow,
            surface: Color(0xFF171717),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: black,
            foregroundColor: yellow,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: yellow,
              foregroundColor: black,
            ),
          ),
        ),
        home: const AuthGate(),
        routes: {
          '/login': (_) => const LoginView(),
          '/signup': (_) => const SignupView(),
          '/my-bookings': (_) => const CustomerBookingsView(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/booking') {
            final service = settings.arguments as ServiceModel;

            return MaterialPageRoute(
              builder: (_) => BookingView(
                service: service,
              ),
            );
          }

          return null;
        },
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
        if (authSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const LoadingScreen();
        }

        final user = authSnapshot.data;

        if (user == null) {
          return const LoginView();
        }

        return FutureBuilder<
            DocumentSnapshot<Map<String, dynamic>>>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get(),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const LoadingScreen();
            }

            if (userSnapshot.hasError ||
                !userSnapshot.hasData ||
                !userSnapshot.data!.exists) {
              return const LoginView();
            }

            final data = userSnapshot.data!.data();
            final role = data?['role'];

            if (role == 'owner') {
              return const OwnerDashboard();
            }

            if (role == 'customer') {
              return const CustomerDashboard();
            }

            return const LoginView();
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


import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'manage_services_view.dart';
import 'appointments_view.dart';
import 'working_hours_view.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});

  static const Color black = Color(0xFF080808);
  static const Color yellow = Color(0xFFFFD700);
  static const Color darkCard = Color(0xFF171717);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final ownerId = user?.uid ?? '';

    return Scaffold(
      backgroundColor: black,

      appBar: AppBar(
        backgroundColor: black,
        foregroundColor: yellow,
        title: const Text(
          'LUMORA OWNER',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              if (!context.mounted) return;

              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              const Text(
                'Welcome, Owner!',
                style: TextStyle(
                  color: yellow,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                user?.email ?? 'Salon Owner',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Salon Management',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              // Manage Services
              _dashboardCard(
                context: context,
                icon: Icons.spa,
                title: 'Manage Services',
                subtitle: 'Add, edit and delete salon services',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageServicesView(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 15),

              // Appointments
              _dashboardCard(
                context: context,
                icon: Icons.calendar_month,
                title: 'Appointments',
                subtitle: 'View and manage customer bookings',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AppointmentsView(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 15),

              // Working Hours
              _dashboardCard(
                context: context,
                icon: Icons.access_time,
                title: 'Working Hours',
                subtitle: 'Set salon opening and closing times',
                onTap: () {
                  if (ownerId.isEmpty) return;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WorkingHoursView(
                        ownerId: ownerId,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),

              // Logout Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();

                    if (!context.mounted) return;

                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/login',
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: yellow,
                    side: const BorderSide(
                      color: yellow,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Dashboard Card Widget
  static Widget _dashboardCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: darkCard,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: yellow.withValues(alpha: 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),

        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Row(
            children: [
              Container(
                height: 55,
                width: 55,
                decoration: BoxDecoration(
                  color: yellow,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: black,
                  size: 28,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                color: yellow,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

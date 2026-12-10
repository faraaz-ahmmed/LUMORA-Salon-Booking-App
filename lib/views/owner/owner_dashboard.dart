
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import 'manage_services_view.dart';
import 'appointments_view.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});

  static const Color yellow = Color(0xFFFFD700);
  static const Color darkGrey = Color(0xFF171717);

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'LUMORA • Owner',
          style: TextStyle(
            color: yellow,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              context.read<AuthViewModel>().logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'OWNER DASHBOARD',
            style: TextStyle(
              color: yellow,
              fontSize: 13,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Welcome, ${user?.name ?? 'Owner'}',
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Manage your salon from one place.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 28),

          _dashboardCard(
            icon: Icons.design_services,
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

          _dashboardCard(
            icon: Icons.access_time,
            title: 'Working Hours',
            subtitle: 'Manage salon opening and closing times',
            comingSoon: true,
          ),

          const SizedBox(height: 15),

          _dashboardCard(
            icon: Icons.event_note,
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

          const SizedBox(height: 28),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: darkGrey,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: yellow.withValues(alpha: 0.3),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: yellow,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Getting Started',
                      style: TextStyle(
                        color: yellow,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  'Manage your salon services and customer '
                  'appointments from this dashboard.',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dashboardCard({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    bool comingSoon = false,
  }) {
    return Card(
      color: darkGrey,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        leading: Icon(
          icon,
          color: yellow,
          size: 32,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        subtitle: Text(
          comingSoon ? '$subtitle • Coming soon' : subtitle,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: Icon(
          comingSoon ? Icons.lock_outline : Icons.chevron_right,
          color: comingSoon ? Colors.grey : yellow,
        ),
        onTap: comingSoon ? null : onTap,
      ),
    );
  }
}

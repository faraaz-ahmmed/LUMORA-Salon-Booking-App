
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import 'customer_services_view.dart';
import 'customer_bookings_view.dart';

class CustomerDashboard extends StatelessWidget {
  const CustomerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LUMORA • Customer'),
        actions: [
          IconButton(
            onPressed: () async {
              await context.read<AuthViewModel>().logout();
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Hello, ${user?.name ?? 'Customer'}',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Color(0xFFFFD700),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Find your style. Book your moment.'),
          const SizedBox(height: 28),

          // Browse Services
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(
                Icons.storefront,
                color: Color(0xFFFFD700),
                size: 32,
              ),
              title: const Text(
                'Browse Services',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'Explore available salon services',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CustomerServicesView(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 14),

          // My Bookings
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(
                Icons.calendar_month,
                color: Color(0xFFFFD700),
                size: 32,
              ),
              title: const Text(
                'My Bookings',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: const Text(
                'View your appointments and booking status',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CustomerBookingsView(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 14),

          // Favorites - Coming soon
          const Card(
            child: ListTile(
              contentPadding: EdgeInsets.all(16),
              leading: Icon(
                Icons.favorite_border,
                color: Color(0xFFFFD700),
                size: 32,
              ),
              title: Text(
                'Favorites',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Coming soon'),
            ),
          ),
        ],
      ),
    );
  }
}

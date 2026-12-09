import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'customer_services_view.dart';

class CustomerDashboard extends StatelessWidget {
  const CustomerDashboard({super.key});
  @override Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().profile;
    return Scaffold(appBar: AppBar(title: const Text('LUMORA • Customer'), actions: [
      IconButton(onPressed: () => context.read<AuthViewModel>().logout(), icon: const Icon(Icons.logout)),
    ]), body: ListView(padding: const EdgeInsets.all(20), children: [
      Text('Hello, ${user?.name ?? 'Customer'}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), const Text('Find your style. Book your moment.'),
      const SizedBox(height: 24),
      Card(child: ListTile(leading: const Icon(Icons.storefront, color: Color(0xFFFFD700)), title: const Text('Browse Services'), subtitle: const Text('Explore available salon services'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerServicesView())))),
      const Card(child: ListTile(leading: Icon(Icons.calendar_month, color: Color(0xFFFFD700)), title: Text('My Bookings'), subtitle: Text('Coming in next step'))),
      const Card(child: ListTile(leading: Icon(Icons.favorite_border, color: Color(0xFFFFD700)), title: Text('Favorites'), subtitle: Text('Coming in next step'))),
    ]));
  }
}

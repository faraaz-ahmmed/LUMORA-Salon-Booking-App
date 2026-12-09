import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'manage_services_view.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});
  @override Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().profile;
    return Scaffold(appBar: AppBar(title: const Text('LUMORA • Owner'), actions: [
      IconButton(onPressed: () => context.read<AuthViewModel>().logout(), icon: const Icon(Icons.logout)),
    ]), body: ListView(padding: const EdgeInsets.all(20), children: [
      Text('Welcome, ${user?.name ?? 'Owner'}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), const Text('Manage your salon from one place.'),
      const SizedBox(height: 24),
      Card(child: ListTile(leading: const Icon(Icons.design_services, color: Color(0xFFFFD700)), title: const Text('Manage Services'), subtitle: const Text('Add, edit and delete services'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageServicesView())))),
      const Card(child: ListTile(leading: Icon(Icons.access_time, color: Color(0xFFFFD700)), title: Text('Working Hours'), subtitle: Text('Coming in next step'))),
      const Card(child: ListTile(leading: Icon(Icons.event_note, color: Color(0xFFFFD700)), title: Text('Appointments'), subtitle: Text('Coming in next step'))),
    ]));
  }
}

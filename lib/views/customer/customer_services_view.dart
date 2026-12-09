import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/service_service.dart';
import '../../viewmodels/service_viewmodel.dart';

class CustomerServicesView extends StatelessWidget {
  const CustomerServicesView({super.key});
  @override Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => ServiceViewModel(ServiceService())..watchAll(),
    child: const _CustomerServicesBody(),
  );
}
class _CustomerServicesBody extends StatelessWidget {
  const _CustomerServicesBody();
  @override Widget build(BuildContext context) {
    final vm = context.watch<ServiceViewModel>();
    return Scaffold(appBar: AppBar(title: const Text('Salon Services')),
      body: vm.loading ? const Center(child: CircularProgressIndicator()) :
      vm.error != null && vm.services.isEmpty ? Center(child: Text(vm.error!)) :
      vm.services.isEmpty ? const Center(child: Text('No services available yet.')) :
      ListView.builder(padding: const EdgeInsets.all(16), itemCount: vm.services.length, itemBuilder: (c, i) {
        final s = vm.services[i];
        return Card(child: ListTile(
          leading: const Icon(Icons.content_cut, color: Color(0xFFFFD700)),
          title: Text(s.name), subtitle: Text('${s.description}\n${s.duration} minutes'),
          isThreeLine: true,
          trailing: Text('Rs ${s.price.toStringAsFixed(0)}', style: const TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.bold)),
        ));
      }),
    );
  }
}

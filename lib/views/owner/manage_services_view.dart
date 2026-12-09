import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/service_model.dart';
import '../../services/service_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/service_viewmodel.dart';

class ManageServicesView extends StatelessWidget {
  const ManageServicesView({super.key});
  @override Widget build(BuildContext context) {
    final uid = context.read<AuthViewModel>().currentUser!.uid;
    return ChangeNotifierProvider(create: (_) => ServiceViewModel(ServiceService())..watchOwner(uid), child: const _ManageBody());
  }
}
class _ManageBody extends StatelessWidget {
  const _ManageBody();

  Future<void> _showForm(BuildContext context, {ServiceModel? item}) async {
    final name = TextEditingController(text: item?.name ?? '');
    final desc = TextEditingController(text: item?.description ?? '');
    final price = TextEditingController(text: item?.price.toString() ?? '');
    final duration = TextEditingController(text: item?.duration.toString() ?? '30');
    final form = GlobalKey<FormState>();
    final save = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: Text(item == null ? 'Add Service' : 'Edit Service'),
      content: Form(key: form, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Service name'), validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null),
        TextFormField(controller: desc, decoration: const InputDecoration(labelText: 'Description')),
        TextFormField(controller: price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Price (PKR)'), validator: (v) => double.tryParse(v ?? '') == null || double.parse(v!) < 0 ? 'Enter valid price' : null),
        TextFormField(controller: duration, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Duration (minutes)'), validator: (v) => int.tryParse(v ?? '') == null || int.parse(v!) <= 0 ? 'Enter valid duration' : null),
      ]))),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')), ElevatedButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(c, true); }, child: const Text('Save'))],
    ));
    if (save == true && context.mounted) {
      final vm = context.read<ServiceViewModel>();
      final uid = context.read<AuthViewModel>().currentUser!.uid;
      final ok = item == null
        ? await vm.add(name.text, desc.text, double.parse(price.text), int.parse(duration.text), uid)
        : await vm.update(ServiceModel(id: item.id, name: name.text, description: desc.text, price: double.parse(price.text), duration: int.parse(duration.text), ownerId: item.ownerId));
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Service saved' : vm.error ?? 'Save failed')));
    }
    name.dispose(); desc.dispose(); price.dispose(); duration.dispose();
  }

  @override Widget build(BuildContext context) {
    final vm = context.watch<ServiceViewModel>();
    return Scaffold(appBar: AppBar(title: const Text('Manage Services')),
      floatingActionButton: FloatingActionButton.extended(backgroundColor: const Color(0xFFFFD700), foregroundColor: Colors.black, onPressed: () => _showForm(context), icon: const Icon(Icons.add), label: const Text('Add Service')),
      body: vm.loading ? const Center(child: CircularProgressIndicator()) : vm.error != null && vm.services.isEmpty ? Center(child: Text(vm.error!)) : vm.services.isEmpty ? const Center(child: Text('No services yet. Tap Add Service.')) : ListView.builder(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), itemCount: vm.services.length, itemBuilder: (c, i) {
        final s = vm.services[i];
        return Card(child: ListTile(title: Text(s.name), subtitle: Text('${s.description}\nPKR ${s.price.toStringAsFixed(0)} • ${s.duration} min'), isThreeLine: true, trailing: PopupMenuButton<String>(onSelected: (v) async {
          if (v == 'edit') await _showForm(context, item: s);
          if (v == 'delete') {
            final yes = await showDialog<bool>(context: context, builder: (d) => AlertDialog(title: const Text('Delete service?'), content: Text('Delete ${s.name}?'), actions: [TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Delete'))]));
            if (yes == true && context.mounted) {
              final ok = await context.read<ServiceViewModel>().delete(s.id);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Deleted' : 'Delete failed')));
            }
          }
        }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))])));
      }),
    );
  }
}

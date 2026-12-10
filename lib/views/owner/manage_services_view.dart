
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/service_model.dart';
import '../../services/service_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/service_viewmodel.dart';

class ManageServicesView extends StatelessWidget {
  const ManageServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthViewModel>().currentUser!.uid;

    return ChangeNotifierProvider(
      create: (_) => ServiceViewModel(ServiceService())..watchOwner(uid),
      child: const _ManageBody(),
    );
  }
}

class _ManageBody extends StatelessWidget {
  const _ManageBody();

  // Add and Edit Service Form
  Future<void> _showForm(
    BuildContext context, {
    ServiceModel? item,
  }) async {
    final nameController = TextEditingController(
      text: item?.name ?? '',
    );

    final descController = TextEditingController(
      text: item?.description ?? '',
    );

    final priceController = TextEditingController(
      text: item?.price.toString() ?? '',
    );

    final durationController = TextEditingController(
      text: item?.duration.toString() ?? '30',
    );

    final formKey = GlobalKey<FormState>();

    try {
      final save = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(
              item == null ? 'Add Service' : 'Edit Service',
            ),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Service Name',
                        prefixIcon: Icon(Icons.spa),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Service name is required';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        prefixIcon: Icon(Icons.description),
                      ),
                      maxLines: 2,
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: priceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price (PKR)',
                        prefixIcon: Icon(Icons.currency_rupee),
                      ),
                      validator: (value) {
                        final price = double.tryParse(value ?? '');

                        if (price == null || price < 0) {
                          return 'Enter a valid price';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Duration (Minutes)',
                        prefixIcon: Icon(Icons.access_time),
                      ),
                      validator: (value) {
                        final duration = int.tryParse(value ?? '');

                        if (duration == null || duration <= 0) {
                          return 'Enter a valid duration';
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    Navigator.pop(dialogContext, true);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );

      if (save != true || !context.mounted) return;

      // Get ViewModel and Messenger before async operation.
      final serviceVM = context.read<ServiceViewModel>();
      final uid = context.read<AuthViewModel>().currentUser!.uid;
      final messenger = ScaffoldMessenger.of(context);

      bool success;

      if (item == null) {
        // Add new service
        success = await serviceVM.add(
          nameController.text.trim(),
          descController.text.trim(),
          double.parse(priceController.text),
          int.parse(durationController.text),
          uid,
        );
      } else {
        // Update existing service
        success = await serviceVM.update(
          ServiceModel(
            id: item.id,
            name: nameController.text.trim(),
            description: descController.text.trim(),
            price: double.parse(priceController.text),
            duration: int.parse(durationController.text),
            ownerId: item.ownerId,
          ),
        );
      }

      if (!messenger.mounted) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Service saved successfully!'
                : serviceVM.error ?? 'Unable to save service',
          ),
        ),
      );
    } finally {
      nameController.dispose();
      descController.dispose();
      priceController.dispose();
      durationController.dispose();
    }
  }

  // Delete Service Confirmation
  Future<void> _deleteService(
    BuildContext context,
    ServiceModel service,
  ) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Service?'),
          content: Text(
            'Are you sure you want to delete ${service.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (yes != true || !context.mounted) return;

    // Get dependencies before awaiting delete.
    final serviceVM = context.read<ServiceViewModel>();
    final messenger = ScaffoldMessenger.of(context);

    final success = await serviceVM.delete(service.id);

    if (!messenger.mounted) return;

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Service deleted successfully!' : 'Delete failed',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ServiceViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Services',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Add Service Button
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFFD700),
        foregroundColor: Colors.black,
        onPressed: () => _showForm(context),
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Service',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: vm.loading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFFD700),
              ),
            )
          : vm.error != null && vm.services.isEmpty
              ? Center(
                  child: Text(
                    vm.error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : vm.services.isEmpty
                  ? const Center(
                      child: Text(
                        'No services yet.\nTap Add Service to create one.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        16,
                        16,
                        90,
                      ),
                      itemCount: vm.services.length,
                      itemBuilder: (context, index) {
                        final service = vm.services[index];

                        return Card(
                          color: const Color(0xFF171717),
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),

                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFFFD700),
                              child: Icon(
                                Icons.spa,
                                color: Colors.black,
                              ),
                            ),

                            title: Text(
                              service.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                '${service.description}\n'
                                'PKR ${service.price.toStringAsFixed(0)}'
                                ' • ${service.duration} min',
                                style: const TextStyle(
                                  color: Colors.white70,
                                ),
                              ),
                            ),

                            isThreeLine: true,

                            trailing: PopupMenuButton<String>(
                              icon: const Icon(
                                Icons.more_vert,
                                color: Color(0xFFFFD700),
                              ),

                              onSelected: (value) async {
                                if (value == 'edit') {
                                  await _showForm(
                                    context,
                                    item: service,
                                  );
                                }

                                if (value == 'delete') {
                                  await _deleteService(
                                    context,
                                    service,
                                  );
                                }
                              },

                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit),
                                      SizedBox(width: 8),
                                      Text('Edit'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      SizedBox(width: 8),
                                      Text('Delete'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}

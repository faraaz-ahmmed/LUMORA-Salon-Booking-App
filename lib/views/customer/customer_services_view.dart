
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/service_viewmodel.dart';
import '../../models/service_model.dart';

class CustomerServicesView extends StatefulWidget {
  const CustomerServicesView({super.key});

  @override
  State<CustomerServicesView> createState() =>
      _CustomerServicesViewState();
}

class _CustomerServicesViewState
    extends State<CustomerServicesView> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ServiceViewModel>().watchAll();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ServiceViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Salon Services',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: Builder(
        builder: (context) {
          if (vm.loading) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFFD700),
              ),
            );
          }

          if (vm.error != null) {
            return Center(
              child: Text(
                'Error: ${vm.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          if (vm.services.isEmpty) {
            return const Center(
              child: Text(
                'No salon services available.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vm.services.length,
            itemBuilder: (context, index) {
              final ServiceModel service = vm.services[index];

              return Card(
                color: const Color(0xFF171717),
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(
                    color: Color(0xFFFFD700),
                  ),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFFD700),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        service.description,
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Rs. ${service.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            '${service.duration} minutes',
                            style: const TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              '/booking',
                              arguments: service,
                            );
                          },
                          child: const Text('BOOK NOW'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

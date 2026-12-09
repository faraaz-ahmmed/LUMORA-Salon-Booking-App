import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/service_model.dart';
import '../services/service_service.dart';

class ServiceViewModel extends ChangeNotifier {
  ServiceViewModel(this._service);
  final ServiceService _service;
  StreamSubscription<List<ServiceModel>>? _sub;
  List<ServiceModel> services = [];
  bool loading = true;
  String? error;

  void watchOwner(String uid) => _watch(_service.ownerServices(uid));
  void watchAll() => _watch(_service.allServices());

  void _watch(Stream<List<ServiceModel>> stream) {
    loading = true; error = null; notifyListeners();
    _sub?.cancel();
    _sub = stream.listen((data) {
      services = data; loading = false; notifyListeners();
    }, onError: (e) {
      error = e.toString(); loading = false; notifyListeners();
    });
  }

  Future<bool> add(String name, String description, double price, int duration, String uid) async {
    try {
      await _service.add(name: name, description: description, price: price, duration: duration, ownerId: uid);
      return true;
    } catch (e) { error = e.toString(); notifyListeners(); return false; }
  }

  Future<bool> update(ServiceModel s) async {
    try {
      await _service.update(id: s.id, name: s.name, description: s.description, price: s.price, duration: s.duration);
      return true;
    } catch (e) { error = e.toString(); notifyListeners(); return false; }
  }

  Future<bool> delete(String id) async {
    try { await _service.delete(id); return true; }
    catch (e) { error = e.toString(); notifyListeners(); return false; }
  }

  @override
  void dispose() { _sub?.cancel(); super.dispose(); }
}

import 'package:flutter/material.dart';

enum UserRole { public, admin, dealer }

class DealerBox {
  final String id;
  final String? assignedDealer;
  final int capacity;
  int usedCount;

  DealerBox({
    required this.id,
    this.assignedDealer,
    this.capacity = 12,
    this.usedCount = 0,
  });

  int get remaining => capacity - usedCount;
}

class InstallationRecord {
  final String vehicleModel;
  final String plateNumber;
  final String dealerName;
  final String installerName;
  final DateTime installationDate;
  final String productSeries;
  final String? productSku;
  final List<String> productTags;
  final List<String>? productUids;
  final String customerName;
  final String customerPhone;
  final String boxId;

  InstallationRecord({
    required this.vehicleModel,
    required this.plateNumber,
    required this.dealerName,
    required this.installerName,
    required this.installationDate,
    required this.productSeries,
    this.productSku,
    this.productTags = const [],
    this.productUids,
    required this.customerName,
    required this.customerPhone,
    required this.boxId,
  });
}

class AppState extends ChangeNotifier {
  UserRole _role = UserRole.public;
  String? _dealerName;
  final List<DealerBox> _boxes = [];
  final List<InstallationRecord> _records = [];

  UserRole get role => _role;
  String? get dealerName => _dealerName;
  List<DealerBox> get boxes => List.unmodifiable(_boxes);
  List<InstallationRecord> get records => List.unmodifiable(_records);

  void loginAdmin() {
    _role = UserRole.admin;
    _dealerName = null;
    notifyListeners();
  }

  void loginDealer(String name) {
    _role = UserRole.dealer;
    _dealerName = name;
    notifyListeners();
  }

  void logout() {
    _role = UserRole.public;
    _dealerName = null;
    notifyListeners();
  }

  DealerBox createBox(String id, {String? assignedDealer}) {
    final exists = _boxes.any((b) => b.id == id);
    if (exists) {
      throw StateError('Box ID already exists');
    }
    final box = DealerBox(id: id, assignedDealer: assignedDealer);
    _boxes.add(box);
    notifyListeners();
    return box;
  }

  void updateBox(String id, {String? assignedDealer, int? capacity}) {
    final index = _boxes.indexWhere((b) => b.id == id);
    if (index < 0) {
      throw StateError('Box not found');
    }
    final current = _boxes[index];
    final newCapacity = capacity ?? current.capacity;
    if (current.usedCount > newCapacity) {
      throw StateError('New capacity is less than used count');
    }
    final updated = DealerBox(
      id: current.id,
      assignedDealer: assignedDealer ?? current.assignedDealer,
      capacity: newCapacity,
      usedCount: current.usedCount,
    );
    _boxes[index] = updated;
    notifyListeners();
  }

  DealerBox? boxById(String id) {
    return _boxes.cast<DealerBox?>().firstWhere(
      (b) => b?.id == id,
      orElse: () => null,
    );
  }

  List<DealerBox> boxesForDealer(String dealer) {
    return _boxes.where((b) => b.assignedDealer == dealer).toList();
  }

  bool canInstall(String boxId) {
    final box = boxById(boxId);
    if (box == null) return false;
    return box.remaining > 0;
  }

  void recordInstallation(InstallationRecord r) {
    final box = boxById(r.boxId);
    if (box == null) {
      throw StateError('Box not found');
    }
    final consume = r.productTags.isNotEmpty ? r.productTags.length : 1;
    if (box.usedCount + consume > box.capacity) {
      throw StateError('Box limit reached');
    }
    box.usedCount += consume;
    _records.add(r);
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found');
    return scope!.notifier!;
  }
}

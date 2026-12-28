import 'package:flutter/material.dart';

import '../models/vehicle_model.dart';
import '../repositories/vehicle_repository.dart';

class VehicleProvider extends ChangeNotifier {
  final VehicleRepository _repository;

  VehicleProvider({
    VehicleRepository? repository,
  }) : _repository = repository ?? VehicleRepository();

  List<VehicleModel> _vehicles = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;

  String? _error;

  List<VehicleModel> get vehicles =>
      List.unmodifiable(_vehicles);

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;
  String? get error => _error;

  bool get canEdit =>
      _hasLoaded && !_isLoading && !_isSaving && !_disposed;

  int get totalVehicles => _vehicles.length;

  // Mengambil kendaraan utama.
  VehicleModel? get primaryVehicle {
    for (final vehicle in _vehicles) {
      if (vehicle.isPrimary) return vehicle;
    }

    return _vehicles.isEmpty ? null : _vehicles.first;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // Memastikan hanya ada satu kendaraan utama.
  List<VehicleModel> _normalize(List<VehicleModel> items) {
    if (items.isEmpty) return [];

    final index = items.indexWhere(
      (item) => item.isPrimary,
    );

    final primaryId = items[index < 0 ? 0 : index].id;

    final result = items.map((item) {
      return item.copyWith(
        isPrimary: item.id == primaryId,
      );
    }).toList();

    result.sort((a, b) {
      if (a.isPrimary == b.isPrimary) {
        return a.name.compareTo(b.name);
      }

      return a.isPrimary ? -1 : 1;
    });

    return result;
  }

  // Memuat kendaraan.
  Future<void> loadVehicles() async {
    if (_isLoading || _isSaving || _disposed) return;

    _isLoading = true;
    _error = null;
    _notify();

    try {
      _vehicles = _normalize(await _repository.getAll());
      _hasLoaded = true;
    } catch (_) {
      _error = 'Gagal memuat kendaraan.';
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // Menyimpan perubahan kendaraan.
  Future<bool> _save(List<VehicleModel> items) async {
    if (!canEdit) return false;

    _isSaving = true;
    _error = null;
    _notify();

    try {
      final normalized = _normalize(items);

      await _repository.saveAll(normalized);

      _vehicles = normalized;

      return true;
    } catch (_) {
      _error = 'Gagal menyimpan kendaraan.';

      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  String _normalizePlate(String value) {
    return value.replaceAll(RegExp(r'\s+'), '').toUpperCase();
  }

  // Memvalidasi informasi kendaraan.
  bool _isValid(VehicleModel vehicle) {
    return vehicle.name.trim().isNotEmpty &&
        vehicle.brand.trim().isNotEmpty &&
        vehicle.plateNumber.trim().isNotEmpty &&
        vehicle.year >= 1900 &&
        vehicle.year <= DateTime.now().year &&
        vehicle.serviceIntervalMonths >= 1 &&
        vehicle.serviceIntervalMonths <= 12 &&
        !DateUtils.dateOnly(vehicle.lastServiceDate)
            .isAfter(DateUtils.dateOnly(DateTime.now()));
  }

  // Menambahkan kendaraan.
  Future<bool> addVehicle(VehicleModel vehicle) async {
    if (!_isValid(vehicle)) return false;

    if (_vehicles.any((item) =>
        item.id == vehicle.id ||
        _normalizePlate(item.plateNumber) ==
            _normalizePlate(vehicle.plateNumber))) {
      return false;
    }

    final makePrimary =
        _vehicles.isEmpty || vehicle.isPrimary;

    return _save([
      ..._vehicles.map((item) {
        return makePrimary
            ? item.copyWith(isPrimary: false)
            : item;
      }),
      vehicle.copyWith(isPrimary: makePrimary),
    ]);
  }

  // Memperbarui kendaraan.
  Future<bool> updateVehicle(VehicleModel vehicle) async {
    if (!_isValid(vehicle)) return false;

    if (!_vehicles.any((item) => item.id == vehicle.id)) {
      return false;
    }

    if (_vehicles.any((item) =>
        item.id != vehicle.id &&
        _normalizePlate(item.plateNumber) ==
            _normalizePlate(vehicle.plateNumber))) {
      return false;
    }

    final updated = _vehicles.map((item) {
      if (item.id == vehicle.id) return vehicle;

      return vehicle.isPrimary
          ? item.copyWith(isPrimary: false)
          : item;
    }).toList();

    return _save(updated);
  }

  // Mengatur kendaraan utama.
  Future<bool> setPrimary(String id) async {
    if (!_vehicles.any((item) => item.id == id)) {
      return false;
    }

    return _save(
      _vehicles.map((item) {
        return item.copyWith(isPrimary: item.id == id);
      }).toList(),
    );
  }

  // Menghapus kendaraan.
  Future<bool> deleteVehicle(String id) async {
    if (!_vehicles.any((item) => item.id == id)) {
      return false;
    }

    return _save(
      _vehicles.where((item) => item.id != id).toList(),
    );
  }

  // Mencatat service yang sudah dilakukan.
  Future<bool> recordService(
    String id,
    DateTime date,
  ) async {
    final index = _vehicles.indexWhere(
      (item) => item.id == id,
    );

    if (index < 0) return false;

    final vehicle = _vehicles[index];
    final serviceDate = DateUtils.dateOnly(date);

    if (serviceDate.isAfter(
          DateUtils.dateOnly(DateTime.now()),
        ) ||
        serviceDate.isBefore(
          DateUtils.dateOnly(vehicle.lastServiceDate),
        )) {
      return false;
    }

    final history = [...vehicle.serviceHistory];

    if (!history.any(
      (item) => DateUtils.isSameDay(item, serviceDate),
    )) {
      history.add(serviceDate);
    }

    history.sort((a, b) => b.compareTo(a));

    return updateVehicle(
      vehicle.copyWith(
        lastServiceDate: serviceDate,
        serviceHistory: List.unmodifiable(history),
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
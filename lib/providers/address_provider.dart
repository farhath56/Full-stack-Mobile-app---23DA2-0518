import 'dart:async';
import 'package:flutter/material.dart';
import '../models/address.dart';
import '../repositories/address_repository.dart';

class AddressProvider with ChangeNotifier {
  final AddressRepository _addressRepo = AddressRepository();
  List<Address> _addresses = [];
  bool _isLoading = false;
  StreamSubscription<List<Address>>? _subscription;

  List<Address> get addresses => _addresses;
  bool get isLoading => _isLoading;
  
  Address? get defaultAddress {
    try {
      return _addresses.firstWhere((address) => address.isDefault);
    } catch (_) {
      return _addresses.isNotEmpty ? _addresses.first : null;
    }
  }

  void initialize(String? userId) {
    _subscription?.cancel();
    if (userId == null) {
      _addresses = [];
      notifyListeners();
      return;
    }
    
    _setLoading(true);
    _subscription = _addressRepo.getUserAddresses(userId).listen((data) {
      _addresses = data;
      _setLoading(false);
    }, onError: (err) {
      _setLoading(false);
    });
  }

  Future<void> addAddress(String userId, Address address) async {
    _setLoading(true);
    try {
      await _addressRepo.addAddress(userId, address);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> setDefaultAddress(String userId, String addressId) async {
    _setLoading(true);
    try {
      await _addressRepo.setDefaultAddress(userId, addressId);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

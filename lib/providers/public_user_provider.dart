import 'package:flutter/material.dart';
import '../models/public_user.dart';
import '../services/public_user_service.dart';

class PublicUserProvider extends ChangeNotifier {
  final PublicUserService _service = PublicUserService();

  PublicUser? _currentUser;
  bool _isLoading = false;
  String? _error;

  PublicUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isRegistered => _currentUser != null;

  Future<void> loadCurrentUser() async {
    _setLoading(true);
    try {
      _currentUser = await _service.getCurrentUser();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register({
    required String name,
    required String placeOfBirth,
    required DateTime dateOfBirth,
    required String address,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      _currentUser = await _service.registerUser(
        name: name,
        placeOfBirth: placeOfBirth,
        dateOfBirth: dateOfBirth,
        address: address,
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}


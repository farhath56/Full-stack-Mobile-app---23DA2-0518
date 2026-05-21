import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../utils/error_handler.dart';

class UserProvider with ChangeNotifier {
  final AuthRepository _authRepo = AuthRepository();
  final UserRepository _userRepo = UserRepository();

  User? _authUser;
  UserModel? _userData;
  bool _isLoading = false;

  User? get authUser => _authUser;
  UserModel? get userData => _userData;
  bool get isLoading => _isLoading;

  UserProvider() {
    _authRepo.authStateChanges.listen((User? user) {
      _authUser = user;
      if (user != null) {
        _fetchUserData(user.uid);
      } else {
        _userData = null;
        notifyListeners();
      }
    });
  }

  Future<void> _fetchUserData(String uid) async {
    _userRepo.getUserData(uid).listen((UserModel? data) {
      _userData = data;
      notifyListeners();
    });
  }

  Future<void> login(String email, String password, BuildContext context) async {
    _setLoading(true);
    try {
      await _authRepo.signInWithEmailAndPassword(email, password);
    } catch (e) {
      ErrorHandler.handleError(context, e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register(String email, String password, String username, BuildContext context) async {
    _setLoading(true);
    try {
      await _authRepo.registerWithEmailAndPassword(email, password, username);
      ErrorHandler.showSuccess(context, 'Registration successful!');
    } catch (e) {
      ErrorHandler.handleError(context, e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile(UserModel updatedUser, BuildContext context) async {
    _setLoading(true);
    try {
      await _userRepo.updateUserData(updatedUser);
      ErrorHandler.showSuccess(context, 'Profile updated successfully!');
    } catch (e) {
      ErrorHandler.handleError(context, e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _authRepo.signOut();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

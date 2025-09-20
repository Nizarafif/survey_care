import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/public_user.dart';

class PublicUserService {
  static const String _currentUserKey = 'public_current_user';
  static const String _usersKey = 'public_users';
  static final Uuid _uuid = const Uuid();

  Future<PublicUser> registerUser({
    required String name,
    required String placeOfBirth,
    required DateTime dateOfBirth,
    required String address,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final user = PublicUser(
      id: _uuid.v4(),
      name: name,
      placeOfBirth: placeOfBirth,
      dateOfBirth: dateOfBirth,
      address: address,
      createdAt: DateTime.now(),
    );

    // Save current user
    await prefs.setString(_currentUserKey, user.toJson());

    // Append to users list
    final users = await getAllUsers();
    users.add(user);
    final usersJson = jsonEncode(users.map((u) => u.toMap()).toList());
    await prefs.setString(_usersKey, usersJson);

    return user;
  }

  Future<PublicUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_currentUserKey);
    if (jsonStr == null) return null;
    return PublicUser.fromJson(jsonStr);
  }

  Future<void> clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  Future<List<PublicUser>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_usersKey);
    if (jsonStr == null) return [];
    final List<dynamic> list = jsonDecode(jsonStr);
    return list
        .map((m) => PublicUser.fromMap(m as Map<String, dynamic>))
        .toList();
  }
}


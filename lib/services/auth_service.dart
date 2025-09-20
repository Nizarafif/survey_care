import 'package:uuid/uuid.dart';
import '../models/user.dart';

class AuthService {
  // static const String _baseUrl = 'https://api.puskesmascare.com'; // Ganti dengan URL API yang sebenarnya
  final Uuid _uuid = const Uuid();

  Future<User> login(String email, String password) async {
    // Simulasi API call - dalam implementasi nyata, ini akan memanggil API backend
    await Future.delayed(const Duration(seconds: 2)); // Simulasi network delay

    // Validasi sederhana untuk demo
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email dan password harus diisi');
    }

    if (!email.contains('@')) {
      throw Exception('Format email tidak valid');
    }

    if (password.length < 6) {
      throw Exception('Password minimal 6 karakter');
    }

    // Simulasi data user
    final user = User(
      id: _uuid.v4(),
      name: email.split('@')[0],
      email: email,
      phone: '081234567890',
      role: email.contains('admin') ? UserRole.admin : UserRole.patient,
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
    );

    return user;
  }

  Future<User> register(
      String name, String email, String phone, String password) async {
    // Simulasi API call
    await Future.delayed(const Duration(seconds: 2));

    // Validasi
    if (name.isEmpty || email.isEmpty || phone.isEmpty || password.isEmpty) {
      throw Exception('Semua field harus diisi');
    }

    if (!email.contains('@')) {
      throw Exception('Format email tidak valid');
    }

    if (password.length < 6) {
      throw Exception('Password minimal 6 karakter');
    }

    if (phone.length < 10) {
      throw Exception('Nomor telepon tidak valid');
    }

    // Simulasi data user baru
    final user = User(
      id: _uuid.v4(),
      name: name,
      email: email,
      phone: phone,
      role: UserRole.patient,
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
    );

    return user;
  }

  Future<void> logout() async {
    // Simulasi API call untuk logout
    await Future.delayed(const Duration(seconds: 1));
  }

  Future<bool> resetPassword(String email) async {
    // Simulasi API call untuk reset password
    await Future.delayed(const Duration(seconds: 2));

    if (!email.contains('@')) {
      throw Exception('Format email tidak valid');
    }

    return true;
  }
}

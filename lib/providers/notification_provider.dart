import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/notification.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationItem> _notifications = [];
  bool _isLoading = false;
  String? _error;

  List<NotificationItem> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  final String _storageKey = 'notifications';

  Future<void> loadNotifications() async {
    _setLoading(true);
    _clearError();

    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList(_storageKey) ?? [];

      _notifications = notificationsJson
          .map((json) => NotificationItem.fromJson(jsonDecode(json)))
          .toList();

      // Sort by creation date (newest first)
      _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      notifyListeners();
    } catch (e) {
      _setError('Gagal memuat notifikasi: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addNotification(NotificationItem notification) async {
    _notifications.insert(0, notification);
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await _saveNotifications();
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> deleteNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> clearAllNotifications() async {
    _notifications.clear();
    await _saveNotifications();
    notifyListeners();
  }

  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson =
          _notifications.map((n) => jsonEncode(n.toJson())).toList();
      await prefs.setStringList(_storageKey, notificationsJson);
    } catch (e) {
      _setError('Gagal menyimpan notifikasi: $e');
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  // Generate sample notifications for demo
  Future<void> generateSampleNotifications() async {
    final sampleNotifications = [
      NotificationItem(
        id: '1',
        title: 'Survei Baru Tersedia',
        message:
            'Survei kepuasan untuk layanan Manajemen telah tersedia. Silakan isi survei Anda.',
        type: NotificationType.survey,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        actionUrl: '/survey',
      ),
      NotificationItem(
        id: '2',
        title: 'Pengingat Survei',
        message:
            'Jangan lupa untuk mengisi survei kepuasan layanan Ibu & Anak yang belum Anda isi.',
        type: NotificationType.reminder,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NotificationItem(
        id: '3',
        title: 'Update Aplikasi',
        message:
            'Versi terbaru aplikasi Puskesmas Care telah tersedia. Update sekarang untuk pengalaman yang lebih baik.',
        type: NotificationType.update,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      NotificationItem(
        id: '4',
        title: 'Pengumuman Penting',
        message:
            'Jadwal pelayanan Puskesmas akan berubah mulai minggu depan. Silakan cek jadwal terbaru.',
        type: NotificationType.announcement,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      NotificationItem(
        id: '5',
        title: 'Maintenance Sistem',
        message:
            'Sistem akan mengalami maintenance pada hari Minggu, 15 Desember 2024 pukul 02:00-04:00 WIB.',
        type: NotificationType.system,
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
    ];

    for (final notification in sampleNotifications) {
      await addNotification(notification);
    }
  }
}








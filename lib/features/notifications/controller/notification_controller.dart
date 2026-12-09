import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/dependency_locator.dart';
import '../../../utils/networks/end_point.dart';
import '../../../utils/networks/network_service.dart';
import '../../../utils/services/app_state_service.dart';

class NotificationController extends GetxController {
  final NetworkService _network = getIt<NetworkService>();

  List<Map<String, dynamic>> notifications = [];
  List<Map<String, dynamic>> reminders = [];
  Map<String, dynamic>? preferences;
  int unreadCount = 0;
  bool isLoading = false;
  String? errorMessage;

  @override
  void onInit() {
    super.onInit();
    if (AppStateService.to().hasValidSession) {
      loadAll();
    }
  }

  Future<void> loadAll() async {
    if (!AppStateService.to().hasValidSession) return;
    isLoading = true;
    errorMessage = null;
    update();

    await Future.wait([
      fetchNotifications(),
      fetchUnreadCount(),
      fetchReminders(),
      fetchPreferences(),
    ]);

    isLoading = false;
    update();
  }

  Future<void> fetchNotifications() async {
    try {
      final resp = await _network.getRequest(
        EndPoint.notifications,
        queryParameters: {'page': 1, 'limit': 30},
      );
      if (resp is Map && resp['data'] is Map && resp['data']['items'] is List) {
        notifications = (resp['data']['items'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
    }
    update();
  }

  Future<void> fetchUnreadCount() async {
    try {
      final resp = await _network.getRequest(EndPoint.notificationUnreadCount);
      if (resp is Map && resp['data'] is Map) {
        unreadCount = (resp['data']['unread_count'] as num?)?.toInt() ?? 0;
      }
    } catch (_) {}
    update();
  }

  Future<void> markAsRead(String id) async {
    try {
      await _network.patchRequest('${EndPoint.notifications}/$id/read');
      for (final n in notifications) {
        if (n['id']?.toString() == id) {
          n['is_read'] = true;
        }
      }
      await fetchUnreadCount();
      update();
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    try {
      await _network.patchRequest('${EndPoint.notifications}/read-all');
      for (final n in notifications) {
        n['is_read'] = true;
      }
      unreadCount = 0;
      update();
    } catch (_) {}
  }

  Future<void> deleteNotification(String id) async {
    try {
      await _network.deleteRequest('${EndPoint.notifications}/$id');
      notifications.removeWhere((n) => n['id']?.toString() == id);
      await fetchUnreadCount();
      update();
    } catch (_) {}
  }

  Future<void> registerDeviceToken({
    required String deviceToken,
    String platform = 'android',
  }) async {
    try {
      await _network.postRequest(
        EndPoint.deviceTokens,
        body: {'device_token': deviceToken, 'platform': platform},
      );
    } catch (_) {}
  }

  Future<void> fetchPreferences() async {
    try {
      final resp = await _network.getRequest(EndPoint.notificationPreferences);
      if (resp is Map && resp['data'] is Map) {
        preferences = Map<String, dynamic>.from(resp['data'] as Map);
      }
    } catch (_) {}
    update();
  }

  Future<bool> updatePreferenceField(String key, dynamic value) async {
    try {
      final resp = await _network.putRequest(
        EndPoint.notificationPreferences,
        body: {key: value},
      );
      if (resp is Map && resp['data'] is Map) {
        preferences = Map<String, dynamic>.from(resp['data'] as Map);
        update();
        return true;
      }
    } catch (e) {
      debugPrint('Failed updating notification pref $key: $e');
    }
    return false;
  }

  Future<void> fetchReminders() async {
    try {
      final resp = await _network.getRequest(
        EndPoint.reminders,
        queryParameters: {'page': 1, 'limit': 30},
      );
      if (resp is Map && resp['data'] is Map && resp['data']['items'] is List) {
        reminders = (resp['data']['items'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    update();
  }

  Future<bool> createReminder({
    required String title,
    required String description,
    required String reminderType,
    required DateTime scheduledAtLocal,
    String? farmId,
  }) async {
    try {
      final body = <String, dynamic>{
        'title': title.trim(),
        'description': description.trim(),
        'reminder_type': reminderType,
        'scheduled_at': scheduledAtLocal.toUtc().toIso8601String(),
        'timezone': 'Asia/Kolkata',
      };
      if (farmId != null && farmId.isNotEmpty) {
        body['farm_id'] = farmId;
      }
      final resp = await _network.postRequest(EndPoint.reminders, body: body);
      if (resp is Map && resp['success'] == true) {
        await fetchReminders();
        return true;
      }
    } catch (e) {
      errorMessage = NetworkService.extractErrorMessage(e);
      update();
    }
    return false;
  }

  Future<void> completeReminder(String id) async {
    try {
      await _network.patchRequest('${EndPoint.reminders}/$id/complete');
      await fetchReminders();
    } catch (_) {}
  }

  Future<void> cancelReminder(String id) async {
    try {
      await _network.patchRequest('${EndPoint.reminders}/$id/cancel');
      await fetchReminders();
    } catch (_) {}
  }

  Future<void> deleteReminder(String id) async {
    try {
      await _network.deleteRequest('${EndPoint.reminders}/$id');
      reminders.removeWhere((r) => r['id']?.toString() == id);
      update();
    } catch (_) {}
  }
}

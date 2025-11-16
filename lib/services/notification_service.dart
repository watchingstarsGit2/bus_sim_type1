import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum NotificationType {
  booking,
  maintenance,
  route,
  wallet,
  system,
}

class NotificationData {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final String? payload;
  final DateTime createdAt;

  NotificationData({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.payload,
    required this.createdAt,
  });
}

class NotificationService {
  NotificationService._();

  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  final StreamController<NotificationData> _notificationController =
      StreamController<NotificationData>.broadcast();

  Stream<NotificationData> get notifications => _notificationController.stream;

  StreamSubscription<RealtimeChannel>? _subscription;

  Future<void> initialize() async {
    try {
      await _setupRealtimeSubscriptions();
    } catch (e) {
      debugPrint('Error initializing notification service: $e');
    }
  }

  Future<void> _setupRealtimeSubscriptions() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;

      _subscription = Supabase.instance.client
          .channel('user_notifications:$userId')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'notifications',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: userId,
            ),
          )
          .subscribe((event) {
        _handleRealtimeNotification(event);
      });
    } catch (e) {
      debugPrint('Error setting up realtime subscriptions: $e');
    }
  }

  void _handleRealtimeNotification(PostgresChangeEvent event) {
    try {
      final payload = event.payload as Map<String, dynamic>;
      final record = payload['record'] as Map<String, dynamic>;

      final notification = NotificationData(
        id: record['id'] as String,
        title: record['title'] as String,
        body: record['body'] as String,
        type: _parseNotificationType(record['type'] as String),
        payload: record['payload'] as String?,
        createdAt: DateTime.parse(record['created_at'] as String),
      );

      _notificationController.add(notification);
    } catch (e) {
      debugPrint('Error handling realtime notification: $e');
    }
  }

  Future<void> sendLocalNotification({
    required String title,
    required String body,
    required NotificationType type,
    String? payload,
  }) async {
    try {
      final notification = NotificationData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        body: body,
        type: type,
        payload: payload,
        createdAt: DateTime.now(),
      );

      _notificationController.add(notification);
    } catch (e) {
      debugPrint('Error sending local notification: $e');
    }
  }

  Future<void> sendBookingNotification({
    required String bookingId,
    required String status,
    required String routeName,
  }) async {
    final title = 'Booking Update';
    final body = 'Your booking for $routeName is now $status';

    await sendLocalNotification(
      title: title,
      body: body,
      type: NotificationType.booking,
      payload: '{"booking_id": "$bookingId", "status": "$status"}',
    );
  }

  Future<void> sendMaintenanceNotification({
    required String busId,
    required String busModel,
  }) async {
    final title = 'Maintenance Required';
    final body = 'Bus $busModel requires maintenance';

    await sendLocalNotification(
      title: title,
      body: body,
      type: NotificationType.maintenance,
      payload: '{"bus_id": "$busId"}',
    );
  }

  Future<void> sendRouteNotification({
    required String routeId,
    required String routeName,
    required String message,
  }) async {
    final title = 'Route Update';
    final body = '$routeName: $message';

    await sendLocalNotification(
      title: title,
      body: body,
      type: NotificationType.route,
      payload: '{"route_id": "$routeId"}',
    );
  }

  Future<void> sendWalletNotification({
    required String transactionType,
    required int amount,
    required String description,
  }) async {
    final title = 'Wallet Update';
    final isIncome = transactionType.toLowerCase().contains('income') ||
                   transactionType.toLowerCase().contains('reward');
    final amountText = '${isIncome ? '+' : '-'}$amount BBucks';
    final body = '$description: $amountText';

    await sendLocalNotification(
      title: title,
      body: body,
      type: NotificationType.wallet,
      payload: '{"type": "$transactionType", "amount": $amount}',
    );
  }

  Future<void> sendSystemNotification({
    required String title,
    required String body,
  }) async {
    await sendLocalNotification(
      title: title,
      body: body,
      type: NotificationType.system,
    );
  }

  NotificationType _parseNotificationType(String typeString) {
    switch (typeString.toLowerCase()) {
      case 'booking':
        return NotificationType.booking;
      case 'maintenance':
        return NotificationType.maintenance;
      case 'route':
        return NotificationType.route;
      case 'wallet':
        return NotificationType.wallet;
      case 'system':
      default:
        return NotificationType.system;
    }
  }

  Stream<NotificationData> getNotificationsByType(NotificationType type) {
    return notifications.where((notification) => notification.type == type);
  }

  void dispose() {
    _subscription?.cancel();
    _notificationController.close();
  }
}

extension NotificationTypeExtension on NotificationType {
  String get displayName {
    switch (this) {
      case NotificationType.booking:
        return 'Booking';
      case NotificationType.maintenance:
        return 'Maintenance';
      case NotificationType.route:
        return 'Route';
      case NotificationType.wallet:
        return 'Wallet';
      case NotificationType.system:
        return 'System';
    }
  }

  String get iconName {
    switch (this) {
      case NotificationType.booking:
        return 'confirmation_number';
      case NotificationType.maintenance:
        return 'build';
      case NotificationType.route:
        return 'map';
      case NotificationType.wallet:
        return 'account_balance_wallet';
      case NotificationType.system:
        return 'info';
    }
  }
}
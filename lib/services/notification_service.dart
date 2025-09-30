import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  bool _permissionsGranted = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    print('🔔 初始化通知服务...');

    const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: false, // 稍后手动请求
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initializationSettingsMacOS = DarwinInitializationSettings(
      requestAlertPermission: false, // 稍后手动请求
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
      macOS: initializationSettingsMacOS,
    );

    try {
      await _notifications.initialize(initializationSettings);
      _isInitialized = true;
      print('✅ 通知服务初始化成功');
    } catch (e) {
      print('❌ 通知服务初始化失败: $e');
    }
  }

  Future<void> showWorkNotification() async {
    if (!_isInitialized) await initialize();
    
    if (!_permissionsGranted) {
      print('⚠️ 通知权限未授权，无法发送通知');
      return;
    }

    print('🔔 发送工作通知...');

    const notificationDetails = NotificationDetails(
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
        subtitle: '护眼提醒',
        threadIdentifier: 'eye_care_timer',
      ),
    );

    try {
      await _notifications.show(
        0,
        '20-20-20护眼提醒',
        '休息时间结束，开始工作吧！',
        notificationDetails,
      );
      print('✅ 工作通知发送成功');
    } catch (e) {
      print('❌ 工作通知发送失败: $e');
    }
  }

  Future<void> showRestNotification() async {
    if (!_isInitialized) await initialize();
    
    if (!_permissionsGranted) {
      print('⚠️ 通知权限未授权，无法发送通知');
      return;
    }

    print('🔔 发送休息通知...');

    const notificationDetails = NotificationDetails(
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
        subtitle: '护眼提醒',
        threadIdentifier: 'eye_care_timer',
      ),
    );

    try {
      await _notifications.show(
        1,
        '20-20-20护眼提醒',
        '工作时间结束，该休息一下了！看看20英尺外的景物。',
        notificationDetails,
      );
      print('✅ 休息通知发送成功');
    } catch (e) {
      print('❌ 休息通知发送失败: $e');
    }
  }

  Future<bool> requestPermissions() async {
    if (!_isInitialized) await initialize();

    print('🔐 请求通知权限...');

    if (defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        final result = await _notifications
            .resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            );
        
        _permissionsGranted = result ?? false;
        
        if (_permissionsGranted) {
          print('✅ 通知权限授权成功');
        } else {
          print('❌ 通知权限被拒绝');
          print('💡 请在系统偏好设置 > 通知 > alarm2 中手动开启通知权限');
        }
        
        return _permissionsGranted;
      } catch (e) {
        print('❌ 请求通知权限失败: $e');
        return false;
      }
    }
    
    _permissionsGranted = true;
    return true;
  }

  Future<bool> checkPermissions() async {
    if (!_isInitialized) await initialize();

    if (defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        final macOSImplementation = _notifications
            .resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
        
        if (macOSImplementation != null) {
          // 检查当前权限状态
          final result = await macOSImplementation.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
          
          _permissionsGranted = result ?? false;
          print('🔍 当前通知权限状态: ${_permissionsGranted ? "已授权" : "未授权"}');
          
          return _permissionsGranted;
        }
      } catch (e) {
        print('❌ 检查通知权限失败: $e');
      }
    }
    
    return _permissionsGranted;
  }

  // 测试通知功能
  Future<void> sendTestNotification() async {
    if (!_isInitialized) await initialize();
    
    print('🧪 发送测试通知...');

    const notificationDetails = NotificationDetails(
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
        subtitle: '测试通知',
        threadIdentifier: 'test_notification',
      ),
    );

    try {
      await _notifications.show(
        999,
        '通知测试',
        '如果你看到这条消息，说明通知功能正常工作！',
        notificationDetails,
      );
      print('✅ 测试通知发送成功');
    } catch (e) {
      print('❌ 测试通知发送失败: $e');
    }
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/timer_service.dart';
import '../services/settings_service.dart';
import '../services/notification_service.dart';
import '../models/app_settings.dart';
import '../widgets/settings_slider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _tempSettings;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    final timerService = Provider.of<TimerService>(context, listen: false);
    _tempSettings = timerService.settings;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          '设置',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _saveSettings,
              child: const Text(
                '保存',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 时间设置部分
            const Text(
              '时间设置',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            SettingsSlider(
              title: '工作时间',
              subtitle: '每个工作周期的持续时间',
              value: _tempSettings.workMinutes.toDouble(),
              min: 1,
              max: 60,
              divisions: 59,
              labelFormatter: (value) => '${value.round()}分钟',
              onChanged: (value) {
                setState(() {
                  _tempSettings = _tempSettings.copyWith(
                    workMinutes: value.round(),
                  );
                  _hasChanges = true;
                });
              },
            ),
            
            SettingsSlider(
              title: '休息时间',
              subtitle: '每次休息的持续时间',
              value: _tempSettings.restSeconds.toDouble(),
              min: 5,
              max: 300,
              divisions: 59,
              labelFormatter: (value) {
                final seconds = value.round();
                if (seconds >= 60) {
                  final minutes = seconds ~/ 60;
                  final remainingSeconds = seconds % 60;
                  return remainingSeconds == 0 
                      ? '${minutes}分钟'
                      : '${minutes}分${remainingSeconds}秒';
                }
                return '${seconds}秒';
              },
              onChanged: (value) {
                setState(() {
                  _tempSettings = _tempSettings.copyWith(
                    restSeconds: value.round(),
                  );
                  _hasChanges = true;
                });
              },
            ),
            
            const SizedBox(height: 32),
            
            // 通知设置部分
            const Text(
              '通知设置',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Card(
              elevation: 2,
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('启用通知'),
                    subtitle: const Text('状态切换时显示系统通知'),
                    value: _tempSettings.enableNotifications,
                    onChanged: (value) {
                      setState(() {
                        _tempSettings = _tempSettings.copyWith(
                          enableNotifications: value,
                        );
                        _hasChanges = true;
                      });
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: const Text('启用声音'),
                    subtitle: const Text('通知时播放提示音'),
                    value: _tempSettings.enableSound,
                    onChanged: (value) {
                      setState(() {
                        _tempSettings = _tempSettings.copyWith(
                          enableSound: value,
                        );
                        _hasChanges = true;
                      });
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: const Text('通知权限'),
                    subtitle: const Text('检查和申请系统通知权限'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: _checkNotificationPermissions,
                          child: const Text('检查权限'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _testNotification,
                          child: const Text('测试通知'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // 关于部分
            const Text(
              '关于',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '20-20-20护眼法则',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '这是一个基于20-20-20护眼法则的提醒应用。该法则建议每工作20分钟，休息20秒，并看向20英尺（约6米）外的景物，以减轻眼部疲劳。',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '使用建议：',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '• 休息时尽量看向远处的景物\n• 可以眨眼或做眼部运动\n• 保持良好的坐姿和屏幕距离',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveSettings() async {
    final timerService = Provider.of<TimerService>(context, listen: false);
    
    // 更新服务中的设置
    timerService.updateSettings(_tempSettings);
    
    // 保存到本地存储
    final success = await SettingsService.saveSettings(_tempSettings);
    
    if (mounted) {
      setState(() {
        _hasChanges = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? '设置已保存' : '保存失败，请重试'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _checkNotificationPermissions() async {
    final notificationService = NotificationService();
    final hasPermission = await notificationService.checkPermissions();
    
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('通知权限状态'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    hasPermission ? Icons.check_circle : Icons.error,
                    color: hasPermission ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Text(hasPermission ? '权限已授权' : '权限未授权'),
                ],
              ),
              if (!hasPermission) ...[
                const SizedBox(height: 16),
                const Text(
                  '要启用通知功能，请按以下步骤操作：\n\n'
                  '1. 打开"系统偏好设置"\n'
                  '2. 选择"通知与专注模式"\n'
                  '3. 在左侧列表中找到"alarm2"\n'
                  '4. 开启"允许通知"选项',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ],
          ),
          actions: [
            if (!hasPermission)
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await notificationService.requestPermissions();
                },
                child: const Text('重新申请权限'),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('确定'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _testNotification() async {
    final notificationService = NotificationService();
    await notificationService.sendTestNotification();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('测试通知已发送，请检查是否收到通知'),
          backgroundColor: Colors.blue,
        ),
      );
    }
  }
}
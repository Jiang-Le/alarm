import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'services/timer_service.dart';
import 'services/notification_service.dart';
import 'services/settings_service.dart';
import 'services/tray_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化窗口管理器
  await windowManager.ensureInitialized();
  
  WindowOptions windowOptions = const WindowOptions(
    size: Size(400, 600),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
  );
  
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.setPreventClose(true);
  });
  
  // 初始化通知服务
  final notificationService = NotificationService();
  await notificationService.initialize();
  
  // 请求通知权限，但不阻塞应用启动
  try {
    final permissionGranted = await notificationService.requestPermissions();
    if (permissionGranted) {
      print('✅ 通知权限授权成功');
    } else {
      print('⚠️ 通知权限未授权，用户可以稍后在设置中手动授权');
    }
  } catch (e) {
    print('❌ 请求通知权限时出错: $e');
  }
  
  runApp(const EyeCareApp());
}

class EyeCareApp extends StatelessWidget {
  const EyeCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TimerService(),
      child: MaterialApp(
        title: '20-20-20护眼提醒',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          fontFamily: 'SF Pro Display',
        ),
        home: const AppInitializer(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> with WindowListener {
  late TimerService _timerService;
  
  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _loadSettings();
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await SettingsService.loadSettings();
    if (mounted) {
      _timerService = Provider.of<TimerService>(context, listen: false);
      _timerService.updateSettings(settings);
      
      // 初始化系统托盘
      await TrayService().initialize(_timerService);
    }
  }

  @override
  void onWindowClose() async {
    // 当用户关闭窗口时，隐藏到托盘而不是退出应用
    bool isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose) {
      await windowManager.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const HomeScreen();
  }
}

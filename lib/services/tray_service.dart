import 'dart:io';
import 'package:system_tray/system_tray.dart';
import 'package:window_manager/window_manager.dart';
import 'timer_service.dart';
import '../models/timer_state.dart';

class TrayService {
  static final TrayService _instance = TrayService._internal();
  factory TrayService() => _instance;
  TrayService._internal();

  final SystemTray _systemTray = SystemTray();
  TimerService? _timerService;
  bool _isInitialized = false;

  Future<void> initialize(TimerService timerService) async {
    if (_isInitialized) return;
    
    _timerService = timerService;
    
    try {
      // 初始化系统托盘
      await _systemTray.initSystemTray(
        iconPath: _getTrayIconPath(),
      );

      // 设置初始化标志
      _isInitialized = true;
      
      // 设置托盘菜单和标题
      await _updateTrayMenu();
      await _updateTrayTitle();
      
      // 设置左键点击事件
      _systemTray.registerSystemTrayEventHandler((eventName) {
        print('托盘事件: $eventName'); // 调试输出
        if (eventName == kSystemTrayEventClick) {
          print('检测到左键点击');
          _showTrayMenu();
        } else if (eventName == kSystemTrayEventRightClick) {
          print('检测到右键点击');
          _showTrayMenu();
        }
      });
      
      // 监听计时器状态变化
      _timerService!.addListener(_onTimerStateChanged);
      print('系统托盘初始化成功');
    } catch (e) {
      print('系统托盘初始化失败: $e');
    }
  }

  String _getTrayIconPath() {
    // 使用应用包内的资源路径
    if (Platform.isMacOS) {
      return 'assets/tray_icon.png';
    } else if (Platform.isWindows) {
      return 'assets/tray_icon.ico';
    } else {
      return 'assets/tray_icon.png';
    }
  }

  Future<void> _updateTrayMenu() async {
    if (!_isInitialized || _timerService == null) return;

    final state = _timerService!.state;
    
    // 根据当前状态确定暂停/开启按钮文本
    String pauseResumeText;
    if (state.status == TimerStatus.stopped) {
      pauseResumeText = '开始计时';
    } else if (state.status == TimerStatus.paused) {
      pauseResumeText = '继续计时';
    } else {
      pauseResumeText = '暂停计时';
    }

    final Menu menu = Menu();
    
    // 显示当前状态
    await menu.buildFrom([
      MenuItemLabel(
        label: '状态: ${state.statusText}',
        enabled: false,
      ),
      MenuSeparator(),
      MenuItemLabel(
        label: pauseResumeText,
        onClicked: (menuItem) => _handlePauseResume(),
      ),
      MenuItemLabel(
        label: '重置',
        onClicked: (menuItem) => _handleReset(),
      ),
      MenuSeparator(),
      MenuItemLabel(
        label: '打开面板',
        onClicked: (menuItem) => _handleShowWindow(),
      ),
      MenuItemLabel(
        label: '退出',
        onClicked: (menuItem) => _handleExit(),
      ),
    ]);

    await _systemTray.setContextMenu(menu);
  }

  void _handlePauseResume() {
    if (_timerService == null) return;
    
    final state = _timerService!.state;
    
    switch (state.status) {
      case TimerStatus.stopped:
        _timerService!.startTimer();
        break;
      case TimerStatus.paused:
        _timerService!.resumeTimer();
        break;
      case TimerStatus.working:
      case TimerStatus.resting:
        _timerService!.pauseTimer();
        break;
    }
  }

  void _handleReset() {
    if (_timerService == null) return;
    _timerService!.stopTimer();
  }

  Future<void> _showTrayMenu() async {
    await _systemTray.popUpContextMenu();
  }

  Future<void> _handleShowWindow() async {
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> _handleExit() async {
    await dispose();
    exit(0);
  }

  void _onTimerStateChanged() {
    // 当计时器状态改变时更新托盘菜单和标题
    _updateTrayMenu();
    _updateTrayTitle();
  }

  Future<void> _updateTrayTitle() async {
    if (!_isInitialized || _timerService == null) return;

    final state = _timerService!.state;
    
    // 根据计时器状态更新托盘标题
    String title = "";
    if (state.status == TimerStatus.working || state.status == TimerStatus.resting) {
      title = state.formattedTime;
    }
    
    await _systemTray.setTitle(title);
  }

  Future<void> dispose() async {
    if (_isInitialized) {
      _timerService?.removeListener(_onTimerStateChanged);
      await _systemTray.destroy();
      _isInitialized = false;
    }
  }
}
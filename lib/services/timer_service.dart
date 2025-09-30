import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/timer_state.dart';
import '../models/app_settings.dart';
import 'notification_service.dart';

class TimerService extends ChangeNotifier {
  Timer? _timer;
  TimerState _state = const TimerState(
    status: TimerStatus.stopped,
    remainingSeconds: 1200, // 20分钟
    totalSeconds: 1200,
  );
  AppSettings _settings = const AppSettings();
  final NotificationService _notificationService = NotificationService();

  TimerState get state => _state;
  AppSettings get settings => _settings;

  void updateSettings(AppSettings newSettings) {
    _settings = newSettings;
    
    // 如果定时器已停止，更新初始时间
    if (_state.status == TimerStatus.stopped) {
      _updateStateForNewCycle();
    }
    
    notifyListeners();
  }

  void startTimer() {
    if (_state.status == TimerStatus.stopped) {
      _updateStateForNewCycle();
    }
    
    _state = _state.copyWith(
      status: _state.status == TimerStatus.resting ? TimerStatus.resting : TimerStatus.working,
    );
    
    _startCountdown();
    notifyListeners();
  }

  void pauseTimer() {
    _timer?.cancel();
    _state = _state.copyWith(status: TimerStatus.paused);
    notifyListeners();
  }

  void resumeTimer() {
    if (_state.status == TimerStatus.paused) {
      _state = _state.copyWith(
        status: _state.remainingSeconds > 0 ? 
          (_state.totalSeconds == _settings.workMinutes * 60 ? TimerStatus.working : TimerStatus.resting) :
          TimerStatus.working,
      );
      _startCountdown();
      notifyListeners();
    }
  }

  void stopTimer() {
    _timer?.cancel();
    _state = const TimerState(
      status: TimerStatus.stopped,
      remainingSeconds: 1200,
      totalSeconds: 1200,
    );
    _updateStateForNewCycle();
    notifyListeners();
  }

  void _startCountdown() {
    _timer?.cancel();
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_state.remainingSeconds > 0) {
        _state = _state.copyWith(
          remainingSeconds: _state.remainingSeconds - 1,
        );
        notifyListeners();
      } else {
        _onTimerComplete();
      }
    });
  }

  void _onTimerComplete() {
    _timer?.cancel();
    
    if (_state.status == TimerStatus.working) {
      // 工作时间结束，开始休息
      _showRestNotification();
      _state = TimerState(
        status: TimerStatus.resting,
        remainingSeconds: _settings.restSeconds,
        totalSeconds: _settings.restSeconds,
        currentCycle: _state.currentCycle,
      );
    } else {
      // 休息时间结束，开始新的工作周期
      _showWorkNotification();
      _state = TimerState(
        status: TimerStatus.working,
        remainingSeconds: _settings.workMinutes * 60,
        totalSeconds: _settings.workMinutes * 60,
        currentCycle: _state.currentCycle + 1,
      );
    }
    
    _startCountdown();
    notifyListeners();
  }

  void _updateStateForNewCycle() {
    _state = TimerState(
      status: TimerStatus.stopped,
      remainingSeconds: _settings.workMinutes * 60,
      totalSeconds: _settings.workMinutes * 60,
      currentCycle: 0,
    );
  }

  Future<void> _showWorkNotification() async {
    if (_settings.enableNotifications) {
      await _notificationService.showWorkNotification();
    }
  }

  Future<void> _showRestNotification() async {
    if (_settings.enableNotifications) {
      await _notificationService.showRestNotification();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
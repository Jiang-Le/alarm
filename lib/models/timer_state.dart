enum TimerStatus {
  working,
  resting,
  paused,
  stopped,
}

class TimerState {
  final TimerStatus status;
  final int remainingSeconds;
  final int totalSeconds;
  final int currentCycle;

  const TimerState({
    required this.status,
    required this.remainingSeconds,
    required this.totalSeconds,
    this.currentCycle = 0,
  });

  TimerState copyWith({
    TimerStatus? status,
    int? remainingSeconds,
    int? totalSeconds,
    int? currentCycle,
  }) {
    return TimerState(
      status: status ?? this.status,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      currentCycle: currentCycle ?? this.currentCycle,
    );
  }

  double get progress => totalSeconds > 0 ? (totalSeconds - remainingSeconds) / totalSeconds : 0.0;

  String get formattedTime {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get statusText {
    switch (status) {
      case TimerStatus.working:
        return '工作时间';
      case TimerStatus.resting:
        return '休息时间';
      case TimerStatus.paused:
        return '已暂停';
      case TimerStatus.stopped:
        return '已停止';
    }
  }
}
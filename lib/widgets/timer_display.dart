import 'package:flutter/material.dart';
import '../models/timer_state.dart';

class TimerDisplay extends StatelessWidget {
  final TimerState timerState;

  const TimerDisplay({
    super.key,
    required this.timerState,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getStatusColor().withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 状态指示器
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getStatusColor(),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              timerState.statusText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // 时间显示
          Text(
            timerState.formattedTime,
            style: TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.bold,
              color: _getStatusColor(),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 进度条
          SizedBox(
            width: 300,
            child: LinearProgressIndicator(
              value: timerState.progress,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor()),
              minHeight: 8,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // 周期计数
          if (timerState.currentCycle > 0)
            Text(
              '已完成 ${timerState.currentCycle} 个工作周期',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (timerState.status) {
      case TimerStatus.working:
        return Colors.blue;
      case TimerStatus.resting:
        return Colors.green;
      case TimerStatus.paused:
        return Colors.orange;
      case TimerStatus.stopped:
        return Colors.grey;
    }
  }
}
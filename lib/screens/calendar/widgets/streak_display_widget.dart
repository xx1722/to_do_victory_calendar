import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/calendar_provider.dart';
import '../../../models/victory_record.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/strings.dart';

class StreakDisplayWidget extends StatelessWidget {
  const StreakDisplayWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CalendarProvider>(
      builder: (context, calendarProvider, child) {
        final streak = calendarProvider.currentStreak;
        final monthlyStats = calendarProvider.monthlyStats;
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 연속 승리 스트릭
                _buildStreakSection(context, streak),
                
                const SizedBox(height: 16),
                
                // 이번 달 통계
                _buildMonthlyStats(context, monthlyStats),
                
                const SizedBox(height: 16),
                
                // 선택된 날짜 정보
                _buildSelectedDateInfo(context, calendarProvider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStreakSection(BuildContext context, int streak) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: streak > 0 
          ? AppColors.primaryGradient 
          : LinearGradient(
              colors: [AppColors.lightGrey, AppColors.grey.withOpacity(0.3)],
            ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: streak > 0 ? AppColors.white : AppColors.grey,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                streak > 0 ? Icons.local_fire_department : Icons.trending_up,
                color: streak > 0 ? AppColors.streakFire : AppColors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.streakTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                if (streak > 0) ...[
                  RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      children: [
                        TextSpan(text: '$streak'),
                        TextSpan(
                          text: AppStrings.streakDays,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Text(
                    AppStrings.noStreakMessage,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (streak > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '🔥 HOT',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMonthlyStats(BuildContext context, Map<String, int> stats) {
    final fullVictories = stats['fullVictories'] ?? 0;
    final partialVictories = stats['partialVictories'] ?? 0;
    final totalDays = stats['totalDays'] ?? 0;
    final successRate = stats['successRate'] ?? 0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '이번 달 통계',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                context,
                '완전 승리',
                '$fullVictories일',
                Icons.emoji_events,
                AppColors.victoryGold,
              ),
            ),
            Expanded(
              child: _buildStatItem(
                context,
                '부분 승리',
                '$partialVictories일',
                Icons.check_circle,
                AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildStatItem(
                context,
                '활동 일수',
                '$totalDays일',
                Icons.calendar_today,
                AppColors.darkGrey,
              ),
            ),
            Expanded(
              child: _buildStatItem(
                context,
                '성공률',
                '$successRate%',
                Icons.trending_up,
                successRate >= 70 ? AppColors.success : AppColors.warning,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.darkGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedDateInfo(BuildContext context, CalendarProvider calendarProvider) {
    final selectedRecord = calendarProvider.selectedDateRecord;
    final isToday = calendarProvider.isToday(calendarProvider.selectedDate);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: AppColors.darkGrey,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday ? '오늘' : _formatDate(calendarProvider.selectedDate),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                if (selectedRecord != null && selectedRecord.goals.isNotEmpty) ...[
                  Text(
                    _getStatusText(selectedRecord),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _getStatusColor(selectedRecord.victoryStatus),
                    ),
                  ),
                ] else ...[
                  Text(
                    '기록이 없습니다',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (selectedRecord != null && selectedRecord.goals.isNotEmpty)
            Text(
              selectedRecord.victoryIcon,
              style: const TextStyle(fontSize: 20),
            ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}월 ${date.day}일';
  }

  String _getStatusText(VictoryRecord record) {
    switch (record.victoryStatus) {
      case VictoryStatus.full:
        return '완전 승리 (${record.completedGoals}/${record.goals.length})';
      case VictoryStatus.partial:
        return '부분 승리 (${record.completedGoals}/${record.goals.length})';
      case VictoryStatus.none:
        return '목표 미달성 (${record.completedGoals}/${record.goals.length})';
    }
  }

  Color _getStatusColor(VictoryStatus status) {
    switch (status) {
      case VictoryStatus.full:
        return AppColors.victoryGold;
      case VictoryStatus.partial:
        return AppColors.primary;
      case VictoryStatus.none:
        return AppColors.error;
    }
  }
}

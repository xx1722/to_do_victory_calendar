import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/goal_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/constants/colors.dart';
import 'widgets/victory_calendar_widget.dart';
import 'widgets/streak_display_widget.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  @override
  void initState() {
    super.initState();
    // 캘린더 화면 진입 시 최신 데이터 로드
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CalendarProvider>().refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.calendarTab),
        actions: [
          IconButton(
            onPressed: () {
              // 오늘로 이동
              context.read<CalendarProvider>().goToToday();
              context.read<GoalProvider>().goToToday();
            },
            icon: const Icon(Icons.today),
            tooltip: '오늘로 이동',
          ),
          IconButton(
            onPressed: () {
              // 데이터 새로고침
              context.read<CalendarProvider>().refresh();
            },
            icon: const Icon(Icons.refresh),
            tooltip: '새로고침',
          ),
        ],
      ),
      body: Consumer<CalendarProvider>(
        builder: (context, calendarProvider, child) {
          if (calendarProvider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('승리 기록을 불러오는 중...'),
                ],
              ),
            );
          }

          if (calendarProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '오류가 발생했습니다',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    calendarProvider.errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      calendarProvider.clearError();
                      calendarProvider.refresh();
                    },
                    child: const Text('다시 시도'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await calendarProvider.refresh();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // 스트릭 및 통계 표시
                  const StreakDisplayWidget(),
                  
                  // 승리 캘린더
                  const VictoryCalendarWidget(),
                  
                  // 하단 여백
                  const SizedBox(height: 20),
                  
                  // 범례
                  _buildLegend(context),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 오늘 날짜로 이동하고 홈 탭으로 전환
          context.read<CalendarProvider>().goToToday();
          context.read<GoalProvider>().goToToday();
          // 홈 탭으로 이동하는 로직은 HomeScreen에서 처리
          Navigator.of(context).pop();
        },
        child: const Icon(Icons.add_task),
        tooltip: '오늘 목표 추가',
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '범례',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegendItem(
                context,
                '🏆',
                '완전 승리',
                '3개 모두 달성',
                AppColors.victoryGold,
              ),
              _buildLegendItem(
                context,
                '✅',
                '부분 승리',
                '1-2개 달성',
                AppColors.primary,
              ),
              _buildLegendItem(
                context,
                '⚪',
                '미달성',
                '목표 없거나 달성 못함',
                AppColors.grey,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context,
    String icon,
    String title,
    String description,
    Color color,
  ) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withOpacity(0.3),
              ),
            ),
            child: Center(
              child: Text(
                icon,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            description,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

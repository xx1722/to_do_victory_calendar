import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/goal_provider.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/settings_provider.dart';
import '../../core/constants/strings.dart';
import '../../core/constants/colors.dart';
import '../calendar/calendar_screen.dart';
import '../history/history_screen.dart';
import '../settings/settings_screen.dart';
import 'widgets/goal_input_widget.dart';
import 'widgets/goal_list_widget.dart';
import 'widgets/victory_animation_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  
  late final List<Widget> _pages;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    
    _pages = [
      const TodayPage(),
      const CalendarScreen(),
      const HistoryScreen(),
      const SettingsScreen(),
    ];

    // Provider 초기화
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GoalProvider>().initialize();
      context.read<CalendarProvider>().initialize();
      context.read<SettingsProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    
    // 캘린더 탭 선택 시 데이터 새로고침
    if (index == 1) {
      context.read<CalendarProvider>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.today),
            label: AppStrings.todayTab,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: AppStrings.calendarTab,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: AppStrings.historyTab,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: AppStrings.settingsTab,
          ),
        ],
      ),
    );
  }
}

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.todayGoals),
        actions: [
          Consumer<GoalProvider>(
            builder: (context, goalProvider, child) {
              if (goalProvider.isAllCompleted && goalProvider.todayGoals.isNotEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(right: 16.0),
                  child: Icon(
                    Icons.emoji_events,
                    color: AppColors.victoryGold,
                    size: 28,
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: Consumer<GoalProvider>(
        builder: (context, goalProvider, child) {
          if (goalProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Column(
            children: [
              // 슬로건
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  AppStrings.appSlogan,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              // 승리 상태 표시
              if (goalProvider.todayGoals.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadowLight,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        goalProvider.isAllCompleted 
                          ? Icons.emoji_events
                          : Icons.track_changes,
                        color: goalProvider.isAllCompleted 
                          ? AppColors.victoryGold 
                          : AppColors.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          goalProvider.isAllCompleted 
                            ? '🎉 오늘 모든 목표를 달성했어요!'
                            : '진행 중: ${goalProvider.completedGoalsCount}/${goalProvider.todayGoals.length}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: goalProvider.isAllCompleted 
                              ? AppColors.victoryGold 
                              : AppColors.darkGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              // 목표 입력
              if (goalProvider.canAddMoreGoals && goalProvider.isSelectedDateToday)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: GoalInputWidget(),
                ),

              // 목표 리스트
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: GoalListWidget(),
                ),
              ),

              // 승리 애니메이션
              const VictoryAnimationWidget(),
            ],
          );
        },
      ),
    );
  }
}
